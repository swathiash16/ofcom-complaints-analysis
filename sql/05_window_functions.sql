-- ============================================================
-- ANALYSIS 5: Window Functions
-- ROW_NUMBER, RANK, LAG, rolling averages, running totals
-- ============================================================

-- 5a: Rank providers within each service type (most recent full year 2024)
SELECT
    service_type,
    provider,
    ROUND(AVG(complaints_per_100k)::NUMERIC, 1)                         AS avg_rate_2024,
    RANK()       OVER (PARTITION BY service_type
                       ORDER BY AVG(complaints_per_100k) DESC)           AS rank_worst,
    ROW_NUMBER() OVER (PARTITION BY service_type
                       ORDER BY AVG(complaints_per_100k) ASC)            AS row_best
FROM ofcom_complaints
WHERE year          = 2024
  AND is_industry_avg = FALSE
GROUP BY service_type, provider
ORDER BY service_type, rank_worst;


-- ============================================================
-- 5b: Running total of complaints — industry average over time
-- Shows cumulative trend in the industry average
-- ============================================================

SELECT
    quarter_label,
    year,
    complaints_per_100k                                               AS quarterly_rate,
    SUM(complaints_per_100k) OVER (
        ORDER BY year, quarter_num
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                                                  AS running_total,
    ROUND(AVG(complaints_per_100k) OVER (
        ORDER BY year, quarter_num
        ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
    )::NUMERIC, 1)                                                    AS rolling_4q_avg
FROM ofcom_complaints
WHERE service_type   = 'fixed_broadband'
  AND is_industry_avg = TRUE
ORDER BY year, quarter_num;


-- ============================================================
-- 5c: Identify each provider's worst ever quarter
-- ============================================================

WITH ranked AS (
    SELECT
        service_type,
        provider,
        quarter_label,
        complaints_per_100k,
        RANK() OVER (
            PARTITION BY service_type, provider
            ORDER BY complaints_per_100k DESC
        ) AS rnk
    FROM ofcom_complaints
    WHERE is_industry_avg = FALSE
)
SELECT
    service_type,
    provider,
    quarter_label AS worst_quarter,
    complaints_per_100k AS peak_complaint_rate
FROM ranked
WHERE rnk = 1
ORDER BY service_type, complaints_per_100k DESC;


-- ============================================================
-- 5d: Year-on-year change per provider using LAG
-- Fixed broadband only — annual averages
-- ============================================================

WITH annual AS (
    SELECT
        provider,
        year,
        ROUND(AVG(complaints_per_100k)::NUMERIC, 1) AS annual_avg
    FROM ofcom_complaints
    WHERE service_type   = 'fixed_broadband'
      AND is_industry_avg = FALSE
    GROUP BY provider, year
)
SELECT
    provider,
    year,
    annual_avg,
    LAG(annual_avg) OVER (PARTITION BY provider ORDER BY year) AS prev_year_avg,
    ROUND(
        (annual_avg - LAG(annual_avg) OVER (PARTITION BY provider ORDER BY year))::NUMERIC
    , 1) AS yoy_change
FROM annual
ORDER BY provider, year;
