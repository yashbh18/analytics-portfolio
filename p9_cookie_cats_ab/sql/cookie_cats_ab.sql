-- p9_cookie_cats_ab: should the first gate move from level 30 to level 40?
-- Data: Cookie Cats A/B test (90,189 players; gate_30 = control, gate_40 = variant)
-- Engine: SQLite (run in-browser with sql.js); table cc loaded from the CSV as-is.

DROP VIEW IF EXISTS p;
CREATE VIEW p AS
SELECT userid, version,
       CAST(sum_gamerounds AS INT)                       AS rounds,
       CASE WHEN retention_1 = 'True' THEN 1 ELSE 0 END  AS r1,
       CASE WHEN retention_7 = 'True' THEN 1 ELSE 0 END  AS r7
FROM cc;

-- 1. Split check (sample ratio mismatch): expected 50/50
SELECT version, COUNT(*) AS players,
       ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM p),2) AS pct
FROM p GROUP BY version;

-- 2. Data quality: outliers and players who never played
SELECT MAX(rounds) AS max_rounds,
       SUM(CASE WHEN rounds = 0 THEN 1 ELSE 0 END) AS zero_round_players,
       ROUND(100.0*AVG(CASE WHEN rounds = 0 THEN 1.0 ELSE 0 END),1) AS pct_zero
FROM p;

-- 3. Headline: 1-day and 7-day retention by arm
SELECT version, COUNT(*) AS players,
       ROUND(100.0*AVG(r1),2) AS d1_pct,
       ROUND(100.0*AVG(r7),2) AS d7_pct,
       ROUND(AVG(rounds),1)   AS avg_rounds
FROM p WHERE rounds < 10000      -- drop the single 49,854-round outlier
GROUP BY version;

-- 4. Where does the gate bite? Retention by engagement band
SELECT CASE WHEN rounds < 30  THEN 'a: <30 rounds (never reach a gate)'
            WHEN rounds < 40  THEN 'b: 30-39 rounds'
            WHEN rounds < 100 THEN 'c: 40-99 rounds'
            ELSE                   'd: 100+ rounds' END AS band,
       version, COUNT(*) AS players,
       ROUND(100.0*AVG(r7),2) AS d7_pct
FROM p WHERE rounds < 10000
GROUP BY band, version ORDER BY band, version;
-- z-tests, the SRM chi-square and confidence intervals are computed from these counts (see README).
