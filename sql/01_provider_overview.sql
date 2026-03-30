-- ============================================================
-- ANALYSIS 1: Provider Overview — Fixed Broadband
-- Which providers generate the most complaints per 100k customers?
-- Source: Real Ofcom data, Q4 2010 – Q3 2025
-- ============================================================

-- 1a: Average complaint rate per provider (broadband, excluding industry average)
SELECT
    provider,
    ROUND(AVG(complaints_per_100k)::NUMERIC, 1) AS avg_complaints_per_100k,
    ROUND(MIN(complaints_per_100k)::NUMERIC, 1) AS min_rate,
    ROUND(MAX(complaints_per_100k)::NUMERIC, 1) AS max_rate,
    COUNT(*)                                    AS quarters_of_data
FROM ofcom_complaints
WHERE service_type = 'fixed_broadband'
  AND is_industry_avg = FALSE
GROUP BY provider
ORDER BY avg_complaints_per_100k DESC;


-- ============================================================
-- 1b: Rank all providers by average broadband complaint rate
-- RANK() means tied providers share the same position
-- ============================================================

SELECT
    provider,
    ROUND(AVG(complaints_per_100k)::NUMERIC, 1) AS avg_complaints_per_100k,
    RANK() OVER (ORDER BY AVG(complaints_per_100k) DESC) AS complaint_rank
FROM ofcom_complaints
WHERE service_type = 'fixed_broadband'
  AND is_industry_avg = FALSE
GROUP BY provider
ORDER BY complaint_rank;


-- ============================================================
-- 1c: Most recent quarter snapshot — Q3 2025
-- How do providers compare right now?
-- ============================================================

SELECT
    service_type,
    provider,
    complaints_per_100k,
    RANK() OVER (PARTITION BY service_type ORDER BY complaints_per_100k DESC) AS rank_within_service
FROM ofcom_complaints
WHERE quarter_label = '2025 Q3'
  AND is_industry_avg = FALSE
ORDER BY service_type, rank_within_service;
