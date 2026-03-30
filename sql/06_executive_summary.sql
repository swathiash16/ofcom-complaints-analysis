-- ============================================================
-- ANALYSIS 6: Executive Summary & Key Findings
-- Stakeholder-ready queries based on real Ofcom data
-- ============================================================

-- 6a: Overall provider scorecard — fixed broadband (2020 onwards)
SELECT
    provider,
    ROUND(AVG(complaints_per_100k)::NUMERIC, 1)                              AS avg_rate_since_2020,
    ROUND(MIN(complaints_per_100k)::NUMERIC, 1)                              AS best_quarter,
    ROUND(MAX(complaints_per_100k)::NUMERIC, 1)                              AS worst_quarter,
    COUNT(*)                                                                  AS quarters_tracked,
    RANK() OVER (ORDER BY AVG(complaints_per_100k) ASC)                      AS overall_rank,
    CASE
        WHEN AVG(complaints_per_100k) <= 5  THEN 'Excellent'
        WHEN AVG(complaints_per_100k) <= 10 THEN 'Good'
        WHEN AVG(complaints_per_100k) <= 15 THEN 'Average'
        ELSE                                     'Below average'
    END AS performance_tier
FROM ofcom_complaints
WHERE service_type   = 'fixed_broadband'
  AND is_industry_avg = FALSE
  AND year            >= 2020
GROUP BY provider
ORDER BY overall_rank;


-- ============================================================
-- 6b: The long-run view — has broadband quality improved overall?
-- Industry average by decade
-- ============================================================

SELECT
    decade,
    ROUND(AVG(complaints_per_100k)::NUMERIC, 1) AS avg_complaints_per_100k,
    COUNT(*)                                     AS data_points
FROM ofcom_complaints
WHERE service_type   = 'fixed_broadband'
  AND is_industry_avg = TRUE
GROUP BY decade
ORDER BY decade;


-- ============================================================
-- 6c: BT vs industry — is BT above or below average by quarter?
-- Useful for spotting where BT outperformed or underperformed
-- ============================================================

SELECT
    bt.quarter_label,
    bt.complaints_per_100k                            AS bt_rate,
    ind.complaints_per_100k                           AS industry_avg,
    ROUND((bt.complaints_per_100k
           - ind.complaints_per_100k)::NUMERIC, 1)   AS gap,
    CASE
        WHEN bt.complaints_per_100k < ind.complaints_per_100k THEN 'Better than industry'
        WHEN bt.complaints_per_100k > ind.complaints_per_100k THEN 'Worse than industry'
        ELSE 'At industry average'
    END AS bt_vs_industry
FROM ofcom_complaints bt
JOIN ofcom_complaints ind
  ON bt.quarter_label = ind.quarter_label
 AND bt.service_type  = ind.service_type
WHERE bt.service_type    = 'fixed_broadband'
  AND bt.provider        = 'BT'
  AND ind.is_industry_avg = TRUE
ORDER BY bt.year, bt.quarter_num;


-- ============================================================
-- 6d: Most improved providers — comparing 2015 vs 2024 average
-- ============================================================

WITH periods AS (
    SELECT
        provider,
        ROUND(AVG(CASE WHEN year = 2015 THEN complaints_per_100k END)::NUMERIC, 1) AS rate_2015,
        ROUND(AVG(CASE WHEN year = 2024 THEN complaints_per_100k END)::NUMERIC, 1) AS rate_2024
    FROM ofcom_complaints
    WHERE service_type   = 'fixed_broadband'
      AND is_industry_avg = FALSE
    GROUP BY provider
)
SELECT
    provider,
    rate_2015,
    rate_2024,
    ROUND((rate_2024 - rate_2015)::NUMERIC, 1)        AS absolute_change,
    CASE
        WHEN rate_2024 < rate_2015  THEN 'Improved'
        WHEN rate_2024 > rate_2015  THEN 'Worsened'
        ELSE                             'No change'
    END AS direction
FROM periods
WHERE rate_2015 IS NOT NULL
  AND rate_2024 IS NOT NULL
ORDER BY absolute_change;
