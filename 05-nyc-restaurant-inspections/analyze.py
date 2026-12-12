"""Download a bounded NYC restaurant inspection snapshot and run SQL Server reporting."""
from argparse import ArgumentParser
from collections import defaultdict
from contextlib import closing
import csv
from datetime import date
import io
import json
import ssl
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import urlopen

import pyodbc
import truststore

API = "https://data.cityofnewyork.us/resource/43nn-pn8j.csv"
FIELDS = ("camis", "boro", "cuisine_description", "inspection_date", "inspection_type", "grade",
          "violation_code", "critical_flag")


def download(start, end):
    context = truststore.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
    size = 2000
    for offset in range(0, 100000, size):
        filter_expression = f"inspection_date >= '{start}T00:00:00' AND inspection_date < '{end}T00:00:00'"
        query = urlencode({"$select": ",".join(FIELDS), "$where": filter_expression, "$order": ":id",
                           "$limit": size, "$offset": offset})
        with urlopen(f"{API}?{query}", timeout=40, context=context) as response:
            payload = response.read().decode("utf-8-sig")
        page = list(csv.DictReader(io.StringIO(payload)))
        yield from page
        if len(page) < size:
            return
    raise ValueError("Selected window exceeds the 100,000-row cap")


def summarize(records, start, end):
    by_event = defaultdict(list)
    for record in records:
        day = date.fromisoformat(record["inspection_date"].split("T", 1)[0])
        if not start <= day < end:
            continue
        key = (int(record["camis"]), day, record["inspection_type"] or "Unknown")
        by_event[key].append(record)
    events, violations = [], []
    for key, rows in sorted(by_event.items()):
        boroughs = {r["boro"] for r in rows if r["boro"] not in ("0", "")}
        cuisines = {r["cuisine_description"] for r in rows if r["cuisine_description"]}
        grades = {r["grade"] for r in rows if r["grade"] in {"A", "B", "C"}}
        events.append((*key, next(iter(boroughs)) if len(boroughs)==1 else "Unknown",
                       next(iter(cuisines)) if len(cuisines)==1 else "Unknown",
                       next(iter(grades)) if len(grades)==1 else None))
        codes = sorted({r["violation_code"] for r in rows if r["violation_code"]})
        violations.extend((*key, code, any(r["violation_code"]==code and r["critical_flag"]=="Critical" for r in rows))
                          for code in codes)
    if not events:
        raise ValueError("no events in the requested date range")
    return events, violations


def report(events, violations, server):
    connection_string = ("DRIVER={ODBC Driver 18 for SQL Server};Trusted_Connection=yes;TrustServerCertificate=yes;"
                         f"SERVER={{{server.replace('}', '}}')}}};DATABASE=master;")
    with closing(pyodbc.connect(connection_string)) as connection:
        cursor=connection.cursor()
        cursor.execute("""
            SET NOCOUNT ON;
            CREATE TABLE #inspection (
                camis int NOT NULL, inspection_date date NOT NULL, inspection_type nvarchar(180) NOT NULL,
                borough nvarchar(80) NOT NULL, cuisine nvarchar(120) NOT NULL, grade char(1),
                PRIMARY KEY(camis,inspection_date,inspection_type)
            );
            CREATE TABLE #violation (
                camis int NOT NULL, inspection_date date NOT NULL, inspection_type nvarchar(180) NOT NULL,
                code varchar(12) NOT NULL, is_critical bit NOT NULL,
                PRIMARY KEY(camis,inspection_date,inspection_type,code)
            );
        """)
        cursor.executemany("INSERT #inspection VALUES (?,?,?,?,?,?)",events)
        if violations:
            cursor.executemany("INSERT #violation VALUES (?,?,?,?,?)",violations)
        cursor.execute(Path(__file__).with_name("report.sql").read_text())
        result={}
        for name in ("summary","borough_cuisine","violation_codes","repeat_inspections"):
            columns=[column[0] for column in cursor.description]
            result[name]=[dict(zip(columns,row,strict=True)) for row in cursor.fetchall()]
            cursor.nextset()
    if (result["summary"][0]["inspection_events"] != len(events) or
        sum(row["recorded_events"] for row in result["violation_codes"]) != len(violations)):
        raise ValueError("SQL counts do not reconcile to the deduplicated source")
    return result


def main():
    parser=ArgumentParser(description=__doc__)
    parser.add_argument("--start",type=date.fromisoformat,required=True)
    parser.add_argument("--end",type=date.fromisoformat,required=True)
    parser.add_argument("--server",default=r".\SQLEXPRESS")
    parser.add_argument("--out",type=Path,required=True)
    args=parser.parse_args()
    if args.end<=args.start or (args.end-args.start).days>366:
        parser.error("Use a positive extraction window up to 366 days.")
    rows=list(download(args.start,args.end))
    events,violations=summarize(rows,args.start,args.end)
    result={"start":args.start,"end_exclusive":args.end,"source_rows":len(rows),**report(events,violations,args.server)}
    args.out.parent.mkdir(parents=True,exist_ok=True)
    args.out.write_text(json.dumps(result,default=str,indent=2)+"\n",encoding="utf-8")
    print(json.dumps(result["summary"][0],default=str))


if __name__=="__main__":
    main()
