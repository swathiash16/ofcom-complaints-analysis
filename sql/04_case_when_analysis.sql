-- ============================================================
-- ANALYSIS 4: CASE WHEN — Banding and Pivoting
-- ============================================================

-- 4a: Band providers by complaint rate in the most recent quarter
SELECT
    service_type,
    provider,
    complaints_per_100k,
    CASE
        WHEN complaints_per_100k <= 5  THEN 'Low (0–5)'
        WHEN complaints_per_100k <= 15 THEN 'Medium (6–15)'
        WHEN complaints_per_100k <= 30 THEN 'High (16–30)'
        ELSE                                'Very High (31+)'
    END AS rate_band
FROM ofcom_complaints
WHERE quarter_label  = '2025 Q3'
  AND is_industry_avg = FALSE
ORDER BY service_type, complaints_per_100k DESC;


-- ============================================================
-- 4b: Pivot — broadband complaint rate by provider across years
-- CASE WHEN used to turn rows into columns
-- ============================================================

SELECT
    provider,
    ROUND(AVG(CASE WHEN year = 2020 THEN complaints_per_100k END)::NUMERIC, 1) AS avg_2020,
    ROUND(AVG(CASE WHEN year = 2021 THEN complaints_per_100k END)::NUMERIC, 1) AS avg_2021,
    ROUND(AVG(CASE WHEN year = 2022 THEN complaints_per_100k END)::NUMERIC, 1) AS avg_2022,
    ROUND(AVG(CASE WHEN year = 2023 THEN complaints_per_100k END)::NUMERIC, 1) AS avg_2023,
    ROUND(AVG(CASE WHEN year = 2024 THEN complaints_per_100k END)::NUMERIC, 1) AS avg_2024,
    ROUND(AVG(CASE WHEN year = 2025 THEN complaints_per_100k END)::NUMERIC, 1) AS avg_2025
FROM ofcom_complaints
WHERE service_type   = 'fixed_broadband'
  AND is_industry_avg = FALSE
GROUP BY provider
ORDER BY avg_2024 DESC NULLS LAST;


-- ============================================================
-- 4c: Complaint direction — has each provider improved since 2022?
-- Compares 2022 average to 2024 average
-- ============================================================

WITH yearly AS (
    SELECT
        provider,
        ROUND(AVG(CASE WHEN year = 2022 THEN complaints_per_100k END)::NUMERIC, 1) AS rate_2022,
        ROUND(AVG(CASE WHEN year = 2024 THEN complaints_per_100k END)::NUMERIC, 1) AS rate_2024
    FROM ofcom_complaints
    WHERE service_type   = 'fixed_broadband'
      AND is_industry_avg = FALSE
    GROUP BY provider
)
SELECT
    provider,
    rate_2022,
    rate_2024,
    ROUND((rate_2024 - rate_2022)::NUMERIC, 1) AS change,
    CASE
        WHEN rate_2024 < rate_2022  THEN 'Improved'
        WHEN rate_2024 > rate_2022  THEN 'Worsened'
        WHEN rate_2024 = rate_2022  THEN 'No change'
        ELSE                             'Insufficient data'
    END AS direction
FROM yearly
WHERE rate_2022 IS NOT NULL
  AND rate_2024 IS NOT NULL
ORDER BY change;
