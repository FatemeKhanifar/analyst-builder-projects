# NYC restaurant inspection outcomes

The [NYC DOHMH dataset 43nn-pn8j](https://data.cityofnewyork.us/d/43nn-pn8j) is a public city source. The guided project idea is attributed to [Analyst Builder](https://analystbuilder.com/projects). SQL Server separates one inspection event per establishment/date/type from its distinct violation codes. If the source records distinct events with the same three fields, the analysis combines them because a stronger event key is unavailable. Establishment identifiers and coordinates are excluded from published results.

~~~powershell
python -m pip install -r requirements.txt
python analyze.py --start 2025-01-01 --end 2025-02-01 --out output/2025-01.json
~~~

SQL Server reconciled 6,657 source rows to 2,190 inspection events across 1,873 establishments. Of these, 1,350 had a consistent A–C grade, including 1,084 A grades (80.3% of A–C events). Another 840 had no consistent A–C grade. Code 10F appeared in 947 events. The results describe recorded January 2025 inspections retrieved on 12 December 2026. Updates and adjudication can revise results. Cuisine and borough counts do not measure causal risk or current cleanliness.

The SQL report includes inspection types, cuisine/borough counts, code frequencies, and repeat visits. Repeated violation rows do not inflate the inspection denominator. Data are subject to the [NYC Open Data terms](https://data.cityofnewyork.us/stories/s/Terms-of-Use/k9k7-3cje). Developed with AI assistance.

Open [RestaurantInspections.pbip](powerbi/RestaurantInspections.pbip) in standard Power BI Desktop and refresh. [The DAX check](powerbi/verify.dax) matched the 2,190 inspection events, 1,350 consistently A–C graded events and 1,084 A grades from SQL Server.

The borough chart places all inspections and the consistently graded subset side by side. The A-share chart uses the consistently graded group as its denominator.

[Persian interview guide](INTERVIEW_GUIDE_FA.md)

Power BI Desktop screenshots are available for [January 2025 inspection outcomes](docs/screenshots/inspection-outcomes.png).
