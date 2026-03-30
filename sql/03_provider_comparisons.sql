-- ============================================================
-- ANALYSIS 3: Provider Comparisons & Subqueries
-- Who performs above/below the industry average?
-- ============================================================

-- 3a: Providers performing ABOVE the industry average (broadband, 2024 onwards)
-- Uses a subquery to calculate the benchmark
SELECT
    provider,
    ROUND(AVG(complaints_per_100k)::NUMERIC, 1) AS avg_rate_since_2024
FROM ofcom_complaints
WHERE service_type   = 'fixed_broadband'
  AND is_industry_avg = FALSE
  AND year            >= 2024
GROUP BY provider
HAVING AVG(complaints_per_100k) < (
    SELECT AVG(complaints_per_100k)
    FROM ofcom_complaints
    WHERE service_type   = 'fixed_broadband'
      AND is_industry_avg = TRUE
      AND year             >= 2024
)
ORDER BY avg_rate_since_2024;


-- ============================================================
-- 3b: Each provider vs the industry average — gap analysis
-- Positive gap = worse than average, negative = better
-- ============================================================

WITH provider_avg AS (
    SELECT
        provider,
        ROUND(AVG(complaints_per_100k)::NUMERIC, 1) AS provider_rate
    FROM ofcom_complaints
    WHERE service_type   = 'fixed_broadband'
      AND is_industry_avg = FALSE
      AND year            >= 2020
    GROUP BY provider
),
industry AS (
    SELECT ROUND(AVG(complaints_per_100k)::NUMERIC, 1) AS industry_rate
    FROM ofcom_complaints
    WHERE service_type   = 'fixed_broadband'
      AND is_industry_avg = TRUE
      AND year            >= 2020
)
SELECT
    p.provider,
    p.provider_rate,
    i.industry_rate,
    ROUND((p.provider_rate - i.industry_rate)::NUMERIC, 1) AS gap_vs_industry,
    CASE
        WHEN p.provider_rate < i.industry_rate THEN 'Better than average'
        WHEN p.provider_rate = i.industry_rate THEN 'At average'
        ELSE 'Worse than average'
    END AS performance
FROM provider_avg p
CROSS JOIN industry i
ORDER BY gap_vs_industry;


-- ============================================================
-- 3c: Multi-service comparison — BT vs Sky vs Virgin Media
-- Side-by-side across all service types, last 2 years
-- ============================================================

SELECT
    service_type,
    provider,
    ROUND(AVG(complaints_per_100k)::NUMERIC, 1) AS avg_rate_2023_2025
FROM ofcom_complaints
WHERE provider    IN ('BT', 'Sky', 'Virgin Media')
  AND year         >= 2023
  AND is_industry_avg = FALSE
GROUP BY service_type, provider
ORDER BY service_type, avg_rate_2023_2025 DESC;
