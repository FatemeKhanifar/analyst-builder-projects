# Analyst Builder case studies

Seven independently implemented BI and analytics cases inspired by the [Analyst Builder project catalog](https://analystbuilder.com/projects). The public project pages were checked on 12 December 2026. The original course files and their redistribution terms were unavailable. Each case documents its verified alternative or explicitly synthetic fixture. AI assistance was used for implementation, tests and documentation.

| Case study | Focus |
| --- | --- |
| [Loan default outcomes](01-loan-default-risk/) | Mature origination cohorts and 12-month outcome coverage |
| [Healthcare claim costs](02-healthcare-claims/) | Service spend, paid-to-billed ratio, and high-cost tail |
| [Patient profile and diagnosis trends](03-patient-diagnosis-trends/) | Patient/visit grain, code coverage, and fictional group trends |
| [Basketball player-season ranking](04-nba-player-statistics/) | Eligibility and scoring-weight sensitivity on simulated players |
| [NYC restaurant inspections](05-nyc-restaurant-inspections/) | Event/violation grains, grades and repeat inspections |
| [Asheville short-term listings](06-asheville-airbnb/) | Price distribution, availability and recent reviews |
| [U.S. EV registrations](07-us-ev-market-share/) | Multi-year registration counts and fleet share |

Use the setup instructions and Persian interview guides within each case. The Power BI Projects contain aggregate report inputs and native DAX measures. The SQL assertions and model-level checks can be reproduced locally.

## Related flagship repositories

- [BrightCart Profitability and Marketing ROI](https://github.com/FatemeKhanifar/BrightCart-Profitability-Marketing-ROI-Analysis)
- [NYC Motor Vehicle Collisions](https://github.com/FatemeKhanifar/nyc-motor-vehicle-collisions)
- [SaaS Revenue and Churn](https://github.com/FatemeKhanifar/saas-revenue-churn-analysis)

## Verification

SQL Server ran each case. The seven native semantic models also refreshed locally and their DAX headline results matched the SQL outputs. The Power BI JSON definitions passed Microsoft schema validation. Standalone Desktop canvas and screenshot checks are tracked separately.
