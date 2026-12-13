# Loan default outcomes

Describe 12-month default outcomes by origination cohort, term and interest band. The source is a deterministic synthetic personal-loan fixture generated in T-SQL. The original guided dataset and rights could not be verified.

One row per loan with origination date, principal, term, rate and an optional default date. A loan enters the denominator only if 12 months were observable by 1 January 2026. A default is an event before the 12-month endpoint. Partial outcome windows stay missing.

## Verify

~~~powershell
sqlcmd -S '.\SQLEXPRESS' -E -C -b -I -i analyze.sql
~~~

SQL Server verified 1,800 loans, of which 1,432 were mature and 368 were excluded from the outcome denominator. There were 146 defaults in mature loans, a 10.20% rate. The differences reflect the generator. This exercise offers no borrower scores, causal conclusions or lending decisions.

Open [the Power BI Project](powerbi/LoanRisk.pbip) in standard Power BI Desktop and refresh the embedded SQL summary. The case is based on the [Analyst Builder catalog](https://analystbuilder.com/projects) and was developed with AI assistance on 12 December 2026.

[Persian interview guide](INTERVIEW_GUIDE_FA.md)

Power BI Desktop screenshots are available for [Synthetic loan cohorts](docs/screenshots/synthetic-loan-cohorts.png).
