-- ============================================================
-- Cookie Cats A/B Test — Analysis SQL
-- Table: cookie_cats (userid, version, sum_gamerounds, retention_1, retention_7)
-- version = gate_30 (control) or gate_40 (test)
-- ============================================================

-- 1. Group sizes — sanity check that randomization split evenly
SELECT
    version,
    COUNT(*)                                            AS players,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)  AS pct_of_total
FROM cookie_cats
GROUP BY version;

-- 2. Day-1 and Day-7 retention rates by group
SELECT
    version,
    COUNT(*)                                                     AS players,
    ROUND(100.0 * AVG(CASE WHEN retention_1 THEN 1 ELSE 0 END), 3) AS d1_retention_pct,
    ROUND(100.0 * AVG(CASE WHEN retention_7 THEN 1 ELSE 0 END), 3) AS d7_retention_pct
FROM cookie_cats
GROUP BY version;

-- 3. Absolute lift between groups (test - control), side by side
WITH r AS (
    SELECT
        version,
        AVG(CASE WHEN retention_1 THEN 1.0 ELSE 0 END) AS d1,
        AVG(CASE WHEN retention_7 THEN 1.0 ELSE 0 END) AS d7
    FROM cookie_cats
    GROUP BY version
)
SELECT
    ROUND(100.0 * (MAX(CASE WHEN version='gate_40' THEN d1 END)
                 - MAX(CASE WHEN version='gate_30' THEN d1 END)), 3) AS d1_diff_pp,
    ROUND(100.0 * (MAX(CASE WHEN version='gate_40' THEN d7 END)
                 - MAX(CASE WHEN version='gate_30' THEN d7 END)), 3) AS d7_diff_pp
FROM r;

-- 4. Engagement: average game rounds by group (excluding the known extreme outlier)
SELECT
    version,
    ROUND(AVG(sum_gamerounds), 1)                  AS avg_rounds,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY sum_gamerounds) AS median_rounds
FROM cookie_cats
WHERE sum_gamerounds < 50000
GROUP BY version;

-- 5. Does playing more rounds associate with retention?
--    Bucket players by engagement and look at D7 retention per bucket.
SELECT
    CASE
        WHEN sum_gamerounds = 0           THEN '0'
        WHEN sum_gamerounds BETWEEN 1 AND 5   THEN '1-5'
        WHEN sum_gamerounds BETWEEN 6 AND 20  THEN '6-20'
        WHEN sum_gamerounds BETWEEN 21 AND 50 THEN '21-50'
        ELSE '50+'
    END                                                          AS rounds_bucket,
    COUNT(*)                                                     AS players,
    ROUND(100.0 * AVG(CASE WHEN retention_7 THEN 1 ELSE 0 END), 2) AS d7_retention_pct
FROM cookie_cats
WHERE sum_gamerounds < 50000
GROUP BY 1
ORDER BY MIN(sum_gamerounds);
