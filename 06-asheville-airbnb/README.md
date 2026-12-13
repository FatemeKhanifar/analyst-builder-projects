# Asheville short-term listing snapshot

Analyze published nightly prices, host concentration, calendar availability and recent reviews from [Inside Airbnb](https://insideairbnb.com/get-the-data/). The Asheville download is dated 19 September 2026. Individual records were collected on 19–20 September. Inside Airbnb provides the snapshot under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The report contains aggregates and excludes listing and host identities.

~~~powershell
python -m pip install -r requirements.txt
New-Item -ItemType Directory -Force data
curl.exe -fL 'https://data.insideairbnb.com/united-states/nc/asheville/2026-09-19/data/listings.csv.gz' -o data/listings-2026-09-19.csv.gz
python analyze.py data/listings-2026-09-19.csv.gz --out output/listings-2026-09-19.json
~~~

Archive SHA-256 `938afd9f96046a6106101e268ab1a8e28ee69d43e6f0c8a57483fd619ee9609e`. SQL Server reconciled 2,865 unique listings from 1,730 hosts. The ten largest hosts in the snapshot accounted for 398 listings (13.9%). There were 301 missing prices and 198 listings with zero stated availability. The median for entire homes in the largest source area, 28806, was 214.17 USD across 608 available price records and 695 listings overall.

Price quartiles use nonmissing posted nightly USD amounts. The source area labels are postal-code groups. Calendar availability and review counts over the preceding 30 days are imperfect activity proxies. Neither measures booked nights. The snapshots may include suspended or unavailable listings.

Open [AshevilleListings.pbip](powerbi/AshevilleListings.pbip) in standard Power BI Desktop and refresh. The case is based on the [Analyst Builder catalog](https://analystbuilder.com/projects) and was developed with AI assistance on 12 December 2026.

The grouped price chart shows a separate median for each room type in a postal-code group. [The DAX check](powerbi/verify.dax) matched the 214.17 USD median for entire homes in 28806 and verified that the measure returns blank when the filter includes multiple room types.

[Persian interview guide](INTERVIEW_GUIDE_FA.md)

Power BI Desktop screenshots are available for [Asheville listing snapshot](docs/screenshots/asheville-listing-snapshot.png).
