# Healthcare claim costs

Describe billed and paid spending by service type and group on a deterministic synthetic fixture. The original guided download was unavailable. The labels DX and PX are fictional group identifiers without clinical meaning.

One row per claim. Paid-to-billed is the ratio of sums. Median is calculated within each service type. The high-cost tail ranks claims globally by paid amount. Procedure and diagnosis groups with fewer than ten claims are omitted from public group results.

## Verify

~~~powershell
sqlcmd -S '.\SQLEXPRESS' -E -C -b -I -i analyze.sql
~~~

SQL Server verified 2,400 claims for 520 fictional members, 2,395,560.00 billed and 1,652,278.80 paid. Inpatient claims represented 789,988.80 of paid spending and all 120 highest-paid claims in the fixture. No claims are made about care quality, coverage or patient treatment.

Open [the Power BI Project](powerbi/HealthcareClaims.pbip) in standard Power BI Desktop and refresh the embedded SQL summary. The case is based on the [Analyst Builder catalog](https://analystbuilder.com/projects) and was developed with AI assistance on 12 December 2026.

The service-type chart places billed and paid amounts side by side. [The DAX check](powerbi/verify.dax) returned a 68.97% paid-to-billed ratio on the fixture.

[Persian interview guide](INTERVIEW_GUIDE_FA.md)

Power BI Desktop screenshots are available for [Synthetic healthcare costs](docs/screenshots/synthetic-healthcare-costs.png).
