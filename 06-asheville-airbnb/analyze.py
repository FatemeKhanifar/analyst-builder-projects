"""Load the public Asheville snapshot locally and publish aggregate SQL results only."""
from argparse import ArgumentParser
from contextlib import closing
import csv
from datetime import date
from decimal import Decimal
import gzip
from hashlib import file_digest
import json
from pathlib import Path

import pyodbc


def load(path):
    ids=set()
    dates=set()
    records=[]
    with gzip.open(path,"rt",encoding="utf-8-sig",newline="") as stream:
        for record in csv.DictReader(stream):
            listing_id=int(record["id"])
            if listing_id in ids:
                raise ValueError(f"duplicate listing ID: {listing_id}")
            ids.add(listing_id)
            dates.add(date.fromisoformat(record["last_scraped"]))
            price=record["price"].replace("$","").replace(",","").strip()
            amount=Decimal(price) if price else None
            if amount is not None and not Decimal("0") < amount:
                raise ValueError(f"nonpositive listed nightly amount for listing {listing_id}")
            records.append((listing_id,int(record["host_id"]),record["neighbourhood_cleansed"],
                           record["room_type"],amount,int(record["availability_365"]),int(record["number_of_reviews_l30d"])))
    if not records:
        raise ValueError("the listing file is empty")
    return records,sorted(dates)


def summarize(rows, server):
    connection_string=("DRIVER={ODBC Driver 18 for SQL Server};Trusted_Connection=yes;TrustServerCertificate=yes;"
                       f"SERVER={{{server.replace('}', '}}')}}};DATABASE=master;")
    with closing(pyodbc.connect(connection_string)) as connection:
        cursor=connection.cursor()
        cursor.execute("""
            SET NOCOUNT ON;
            CREATE TABLE #listing (
                listing_id bigint PRIMARY KEY, host_id bigint NOT NULL, neighborhood nvarchar(120) NOT NULL,
                room_type nvarchar(30) NOT NULL, nightly_usd decimal(12,2),
                availability_365 smallint NOT NULL CHECK(availability_365 BETWEEN 0 AND 365),
                recent_review_count int NOT NULL CHECK(recent_review_count>=0)
            );
        """)
        cursor.executemany("INSERT #listing VALUES (?,?,?,?,?,?,?)",rows)
        cursor.execute(Path(__file__).with_name("report.sql").read_text())
        result={}
        for name in ("hosts","neighborhoods"):
            while not cursor.description:
                if not cursor.nextset():
                    raise ValueError(f"no {name} rows")
            columns=[column[0] for column in cursor.description]
            result[name]=[dict(zip(columns,row,strict=True)) for row in cursor.fetchall()]
            cursor.nextset()
    if result["hosts"][0]["listings"]!=len(rows) or sum(r["listings"] for r in result["neighborhoods"])!=len(rows):
        raise ValueError("listing totals do not reconcile")
    return result


def main():
    parser=ArgumentParser(description=__doc__)
    parser.add_argument("input",type=Path)
    parser.add_argument("--out",type=Path,required=True)
    parser.add_argument("--server",default=r".\SQLEXPRESS")
    args=parser.parse_args()
    rows,dates=load(args.input)
    result=summarize(rows,args.server)
    with args.input.open("rb") as stream:
        result["archive_sha256"]=file_digest(stream,"sha256").hexdigest()
    result["scrape_dates"]=dates
    result["missing_price"]=sum(row[4] is None for row in rows)
    args.out.parent.mkdir(parents=True,exist_ok=True)
    args.out.write_text(json.dumps(result,default=str,indent=2)+"\n",encoding="utf-8")
    print(json.dumps({key:result[key] for key in ("hosts","archive_sha256","missing_price","scrape_dates")},default=str))


if __name__=="__main__":
    main()
