-- ============================================================
-- ANALYSIS 2: Complaint Trends Over Time
-- Industry average trends across all service types
-- ============================================================

-- 2a: Industry average trend — fixed broadband by quarter
SELECT
    quarter_label,
    year,
    quarter_num,
    complaints_per_100k AS industry_avg_broadband
FROM ofcom_complaints
WHERE service_type  = 'fixed_broadband'
  AND is_industry_avg = TRUE
ORDER BY year, quarter_num;


-- ============================================================
-- 2b: Quarter-on-quarter change using LAG window function
-- Shows how the industry average shifted each quarter
-- ============================================================

WITH broadband_avg AS (
    SELECT
        quarter_label,
        year,
        quarter_num,
        complaints_per_100k AS rate
    FROM ofcom_complaints
    WHERE service_type   = 'fixed_broadband'
      AND is_industry_avg = TRUE
)
SELECT
    quarter_label,
    rate                                                                  AS complaints_per_100k,
    LAG(rate) OVER (ORDER BY year, quarter_num)                          AS prev_quarter,
    rate - LAG(rate) OVER (ORDER BY year, quarter_num)                   AS change,
    ROUND(
        100.0 * (rate - LAG(rate) OVER (ORDER BY year, quarter_num))
        / NULLIF(LAG(rate) OVER (ORDER BY year, quarter_num), 0)
    , 1)                                                                  AS pct_change
FROM broadband_avg
ORDER BY year, quarter_num;


-- ============================================================
-- 2c: All service types — industry average in most recent year
-- Compare how complaint rates differ across services in 2025
-- ============================================================

SELECT
    service_type,
    quarter_label,
    complaints_per_100k
FROM ofcom_complaints
WHERE is_industry_avg = TRUE
  AND year = 2025
ORDER BY service_type, quarter_num;


-- ============================================================
-- 2d: BT complaint trend — fixed broadband only
-- How has BT improved (or worsened) over time?
-- ============================================================

SELECT
    quarter_label,
    year,
    complaints_per_100k                                          AS bt_rate,
    ROUND(AVG(complaints_per_100k) OVER (
        ORDER BY year, quarter_num
        ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
    )::NUMERIC, 1)                                               AS rolling_4q_avg
FROM ofcom_complaints
WHERE service_type  = 'fixed_broadband'
  AND provider      = 'BT'
ORDER BY year, quarter_num;
