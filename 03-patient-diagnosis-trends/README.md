# Patient profile and diagnosis trends

Describe a fictional clinic's patient mix and diagnosis-code coverage. The deterministic SQL fixture uses invented individuals and fictional code groups. The original guided synthetic dataset could not be verified.

The patient dimension has one row per patient and the visit fact has one row per visit. Grouping separates distinct patients and visits. Missing diagnosis and procedure groups remain explicit. Published strata and trend cells require a minimum count of ten.

## Verify

~~~powershell
sqlcmd -S '.\SQLEXPRESS' -E -C -b -I -i analyze.sql
~~~

SQL Server verified 500 fictional patients and 2,000 visits. The visit fact includes 117 missing diagnosis groups and 86 missing procedure groups. Code coverage and sample frequencies do not describe real patient prevalence or treatment.

Open [the Power BI Project](powerbi/PatientTrends.pbip) in standard Power BI Desktop and refresh the embedded SQL summary. The case is based on the [Analyst Builder catalog](https://analystbuilder.com/projects) and was developed with AI assistance on 12 December 2026.

[Persian interview guide](INTERVIEW_GUIDE_FA.md)

Power BI Desktop screenshots are available for [Synthetic patient profile](docs/screenshots/synthetic-patient-profile.png), [Diagnosis trends](docs/screenshots/diagnosis-trends.png).
