"""Reconcile AFDC light-duty vehicle registration counts across states and years."""
from argparse import ArgumentParser
from contextlib import closing
from io import StringIO
import json
from pathlib import Path
from urllib.request import urlopen
import re
import ssl

import pandas as pd
import pyodbc
import truststore

SOURCE = "https://afdc.energy.gov/vehicle-registration"
FUELS = {
    "Electric (EV)": "EV", "Plug-In Hybrid Electric (PHEV)": "PHEV", "Hybrid Electric (HEV)": "HEV",
    "Biodiesel": "Biodiesel", "Ethanol/Flex (E85)": "E85", "Compressed Natural Gas (CNG)": "CNG",
    "Propane": "Propane", "Hydrogen": "Hydrogen", "Methanol": "Methanol", "Gasoline": "Gasoline",
    "Diesel": "Diesel", "Unknown Fuel": "Unknown",
}


def parse(year, html):
    if not re.search(f"{year}\\s+Light-Duty Vehicle Registration Counts by State and Fuel Type", html):
        raise ValueError(f"AFDC page does not identify registration year {year}")
    tables = pd.read_html(StringIO(html), match="Plug-In Hybrid Electric")
    if len(tables) != 1:
        raise ValueError("Expected exactly one AFDC fuel table")
    frame = tables[0]
    frame.columns = [re.sub(r"\s+", " ", str(name)).strip() for name in frame.columns]
    expected = {"State", *FUELS}
    if set(frame.columns) != expected:
        raise ValueError(f"AFDC table columns differ: {list(frame.columns)}")
    totals = frame[frame.State.str.contains(r"^(?:(?:U\.?S\.?\s+)?Total|United States)$",case=False,regex=True)]
    frame=frame.drop(totals.index)
    if len(frame)!=51 or frame.State.nunique()!=51 or "District of Columbia" not in set(frame.State):
        raise ValueError("Expected the 50 states and DC")
    if not len(totals):
        totals = frame[list(FUELS)].sum().to_frame().T
    values = frame[list(FUELS)].apply(pd.to_numeric)
    if values.isna().any().any() or values.lt(0).any().any() or values.mod(100).ne(0).any().any():
        raise ValueError("Invalid numeric counts or non-rounded AFDC data")
    # AFDC may round source totals and jurisdiction counts independently.
    gaps = {FUELS[column]: int(values[column].sum()-totals[column].iloc[0]) for column in FUELS}
    rows=[(year,state,FUELS[column],int(record[column])) for state,record in frame.set_index("State").iterrows() for column in FUELS]
    return rows, gaps


def report(rows, server):
    connection_string=("DRIVER={ODBC Driver 18 for SQL Server};Trusted_Connection=yes;TrustServerCertificate=yes;"
                       f"SERVER={{{server.replace('}', '}}')}}};DATABASE=master;")
    with closing(pyodbc.connect(connection_string)) as connection:
        cursor=connection.cursor()
        cursor.execute("SET NOCOUNT ON; CREATE TABLE #registration (yr smallint, jurisdiction nvarchar(40), fuel varchar(15), registrations bigint, PRIMARY KEY(yr,jurisdiction,fuel));")
        cursor.executemany("INSERT #registration VALUES (?,?,?,?)",rows)
        cursor.execute(Path(__file__).with_name("report.sql").read_text())
        result={}
        for name in ("national","state"):
            headers=[item[0] for item in cursor.description]
            result[name]=[dict(zip(headers,row,strict=True)) for row in cursor.fetchall()]
            cursor.nextset()
    for entry in result["national"]:
        scope=[row for row in rows if row[0]==entry["yr"]]
        actual=(sum(row[3] for row in scope),sum(row[3] for row in scope if row[2]=="EV"))
        if actual!=(entry["all_fuels"],entry["electric"]):
            raise ValueError("National SQL counts do not reconcile to AFDC rows")
    return result


def main():
    parser=ArgumentParser(description=__doc__)
    parser.add_argument("--years",nargs="+",type=int,required=True)
    parser.add_argument("--server",default=r".\SQLEXPRESS")
    parser.add_argument("--out",type=Path,required=True)
    args=parser.parse_args()
    client=truststore.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
    rows,gaps=[],{}
    for year in sorted(set(args.years)):
        with urlopen(f"{SOURCE}?year={year}",timeout=30,context=client) as response:
            html=response.read().decode("utf-8")
        batch,gaps[year]=parse(year,html)
        rows.extend(batch)
    result={"rounded_state_sum_minus_reported_total":gaps,**report(rows,args.server)}
    args.out.parent.mkdir(parents=True,exist_ok=True)
    args.out.write_text(json.dumps(result,default=str,indent=2)+"\n",encoding="utf-8")
    print(json.dumps(result["national"],default=str))


if __name__=="__main__":
    main()
