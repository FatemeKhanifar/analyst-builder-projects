# U.S. electric vehicle registrations

Compare 2024 and 2025 light-duty vehicle registration counts by jurisdiction and fuel type. The U.S. Department of Energy [Alternative Fuels Data Center](https://afdc.energy.gov/vehicle-registration) publishes approximate registration counts based on Experian data and compiled by the National Laboratory of the Rockies. Values are rounded to the nearest 100. The official files were accessed on 12 December 2026. Source tables are fetched on demand.

~~~powershell
python -m pip install -r requirements.txt
python analyze.py --years 2024 2025 --out output/2024-2025.json
~~~

The parser verifies the selected year and the twelve fuel categories. The 50 states and DC appear once each. The provider’s United States row is held separately from the jurisdiction facts. SQL national totals come from consistent jurisdiction categories. Each fuel’s rounded jurisdiction sum matched the displayed national row in both selected years. EV share uses electric registrations divided by all light-duty fuel categories for the same year, including the unknown-fuel category. The report shows the latest selected year when multiple years are in context.

SQL Server verified 4,503,700 battery-electric registrations (1.55%) in 2024 and 5,689,100 (1.94%) in 2025. California had the largest absolute increase, approximately 309,200. Changes represent registration stock, so they cannot establish new-vehicle sales share. A rounded zero may conceal a small underlying count. Individual counts and percent changes should be read with the source’s rounding caveat.

Open [EVRegistrations.pbip](powerbi/EVRegistrations.pbip) in standard Power BI Desktop and refresh. The case follows the [Analyst Builder catalog](https://analystbuilder.com/projects) and was developed with AI assistance.

[Persian interview guide](INTERVIEW_GUIDE_FA.md)

Power BI Desktop screenshots are available for [Light-duty registrations](docs/screenshots/light-duty-registrations.png).
