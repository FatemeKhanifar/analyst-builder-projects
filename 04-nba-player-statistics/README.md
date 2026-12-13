# Basketball player-season ranking

Explore a transparent MVP ranking on simulated player-seasons. The original project file could not be verified. The NBA’s [statistics FAQ](https://www.nba.com/stats/help/faq) indicates that NBA.com statistics are supplied for viewing; no NBA player data or assets are included.

One fictional player-season is one row. Eligibility requires 60 games and 1,500 minutes. Within-season percentile ranks compare points, rebounds and assists per game and true shooting. The balanced weighting is 40/20/20/20, and a scoring-heavy sensitivity weighting is 60/10/10/20.

## Verify

~~~powershell
sqlcmd -S '.\SQLEXPRESS' -E -C -b -I -i analyze.sql
~~~

SQL Server verified 600 fictional player-seasons and one balanced winner per season. In the 2022 simulation, fictional player 4 ranked first under balanced weights and third under the scoring-heavy rule. No claim concerns any real athlete or league season.

Open [the Power BI Project](powerbi/BasketballRankings.pbip) in standard Power BI Desktop and refresh the embedded SQL summary. The case is based on the [Analyst Builder catalog](https://analystbuilder.com/projects) and was developed with AI assistance on 12 December 2026.

The refreshed report showed 169 eligible player-seasons and a maximum of 26.0 points per game. View the Desktop captures of [simulated seasons](docs/screenshots/simulated-seasons.png) and [ranking sensitivity](docs/screenshots/ranking-sensitivity.png).

[Persian interview guide](INTERVIEW_GUIDE_FA.md)
