-- ============================================================
-- PostgreSQL Setup Script
-- Ofcom Telecoms Complaints — Real Data
-- Source: Ofcom Telecoms and Pay TV Complaints Reports
--         https://www.ofcom.org.uk/research-and-data/telecoms-research/complaints
-- ============================================================

DROP TABLE IF EXISTS ofcom_complaints;

CREATE TABLE ofcom_complaints (
    service_type          VARCHAR(30),
    provider              VARCHAR(50),
    year                  INTEGER,
    quarter_num           INTEGER,
    quarter_label         VARCHAR(10),
    complaints_per_100k   NUMERIC(6,1),
    is_industry_avg       BOOLEAN,
    complaint_rate_band   VARCHAR(20),
    decade                VARCHAR(10)
);

-- Import the cleaned CSV (update path to your local file location)
COPY ofcom_complaints
FROM '/your/path/to/data/cleaned/ofcom_complaints_cleaned.csv'
WITH (FORMAT csv, HEADER true);

-- Verify
SELECT COUNT(*)                        AS total_rows     FROM ofcom_complaints;
SELECT service_type, COUNT(*) AS rows  FROM ofcom_complaints GROUP BY service_type;
SELECT MIN(year), MAX(year)            FROM ofcom_complaints;
