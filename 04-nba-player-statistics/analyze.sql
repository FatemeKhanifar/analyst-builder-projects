SET NOCOUNT ON;
CREATE TABLE #player_season (
    player_id int NOT NULL,
    season smallint NOT NULL,
    position varchar(8) NOT NULL,
    age tinyint NOT NULL,
    games tinyint NOT NULL CHECK(games>0),
    minutes int NOT NULL CHECK(minutes>0),
    points int NOT NULL,
    rebounds int NOT NULL,
    assists int NOT NULL,
    field_goals_attempted int NOT NULL,
    free_throws_attempted int NOT NULL,
    PRIMARY KEY(player_id,season)
);
WITH n AS (
    SELECT TOP (150) ROW_NUMBER() OVER (ORDER BY object_id) AS i FROM sys.all_objects
), candidates AS (
    SELECT i,season,CHOOSE(1+i%3,'Guard','Wing','Big') AS position,19+i%13+(season-2022) AS age,
        30+(i*59+season)%53 AS games
    FROM n CROSS JOIN (VALUES (2022),(2023),(2024),(2025)) s(season)
), production AS (
    SELECT *,games*(15+(i*13)%20) AS minutes,games*(4+(i*17+season)%23) AS points,
           games*(1+(i*11)%12) AS rebounds,games*(1+(i*7)%10) AS assists
    FROM candidates
)
INSERT #player_season
SELECT i,season,position,age,games,minutes,points,rebounds,assists,points/2+(i*31)%120,games*(1+i%6) FROM production;
WITH eligible AS (
    SELECT *,1.0*points/games AS ppg,1.0*rebounds/games AS rpg,1.0*assists/games AS apg,
           1.0*points/NULLIF(2*(field_goals_attempted+0.44*free_throws_attempted),0) AS true_shooting
    FROM #player_season WHERE games>=60 AND minutes>=1500
), ranks AS (
    SELECT *, PERCENT_RANK() OVER(PARTITION BY season ORDER BY ppg) AS pts_rank,
              PERCENT_RANK() OVER(PARTITION BY season ORDER BY rpg) AS reb_rank,
              PERCENT_RANK() OVER(PARTITION BY season ORDER BY apg) AS ast_rank,
              PERCENT_RANK() OVER(PARTITION BY season ORDER BY true_shooting) AS ts_rank
    FROM eligible
)
SELECT *,ROW_NUMBER() OVER(PARTITION BY season ORDER BY 0.4*pts_rank+0.2*reb_rank+0.2*ast_rank+0.2*ts_rank DESC,player_id) AS balanced_rank,
         ROW_NUMBER() OVER(PARTITION BY season ORDER BY 0.6*pts_rank+0.1*reb_rank+0.1*ast_rank+0.2*ts_rank DESC,player_id) AS scoring_rank
INTO #rankings FROM ranks;
IF (SELECT COUNT(*) FROM #player_season)<>600 OR (SELECT COUNT(*) FROM #rankings WHERE balanced_rank=1)<>4
    THROW 52400,'Player-season uniqueness or eligibility verification failed.',1;
SELECT season,COUNT(*) AS eligible_player_seasons,MAX(ppg) AS max_points_per_game,AVG(true_shooting) AS mean_player_true_shooting
FROM #rankings GROUP BY season ORDER BY season;
SELECT season,player_id,position,age,games,ppg,rpg,apg,true_shooting,balanced_rank,scoring_rank
FROM #rankings WHERE balanced_rank<=3 OR scoring_rank=1 ORDER BY season,balanced_rank;
