# Ofcom Broadband Complaints Analysis
### End-to-End Data Pipeline | Python · PostgreSQL · SQL

---

## Project Overview

This project analyses real Ofcom Telecoms and Pay TV Complaints data to understand how UK broadband, landline, mobile, and Pay TV providers have performed on complaints over time.

The dataset covers **Q4 2010 – Q3 2025**, spanning **20 providers**, **4 service types**, and **58 quarters** of real complaint rate data published by Ofcom.

---

## Data Source

**Office of Communications (Ofcom)**  
Telecoms and Pay TV Complaints Reports — Q1, Q2, and Q3 2025 editions  
https://www.ofcom.org.uk/research-and-data/telecoms-research/complaints

> Ofcom publishes quarterly reports showing the volume of complaints received per 100,000 customers for major UK telecoms and Pay TV providers. The data is used by Ofcom to hold providers to account and is publicly available under the Open Government Licence.

---

## Project Structure

```
ofcom_project/
│
├── data/
│   ├── raw/                              # Original Ofcom quarterly CSV files (as downloaded)
│   │   ├── q1_2025_raw.csv
│   │   ├── q2_2025_raw.csv
│   │   └── q3_2025_raw.csv
│   └── cleaned/
│       └── ofcom_complaints_cleaned.csv  # Cleaned, long-format dataset ready for SQL
│
├── sql/
│   ├── 00_setup_postgres.sql             # Table creation and CSV import
│   ├── 01_provider_overview.sql          # Complaint rates and rankings by provider
│   ├── 02_trend_analysis.sql             # Quarter-on-quarter trends and LAG analysis
│   ├── 03_provider_comparisons.sql       # Subqueries, gap vs industry average
│   ├── 04_case_when_analysis.sql         # CASE WHEN banding, year pivot
│   ├── 05_window_functions.sql           # RANK, ROW_NUMBER, rolling averages, YoY change
│   └── 06_executive_summary.sql         # Stakeholder scorecard and key findings
│
├── clean_data.py                         # Cleaning, validation, and derived column pipeline
└── README.md
```

---

## Dataset

| Field | Description |
|-------|-------------|
| `service_type` | fixed_broadband, landline, mobile_paymonthly, pay_tv |
| `provider` | BT, Sky, Virgin Media, TalkTalk, EE, Vodafone, Plusnet, and others |
| `year` | 2010 – 2025 |
| `quarter_num` | 1–4 |
| `quarter_label` | e.g. "2025 Q1" |
| `complaints_per_100k` | Ofcom-published complaints per 100,000 customers |
| `is_industry_avg` | TRUE if the row is the industry benchmark, FALSE for individual providers |
| `complaint_rate_band` | Derived: Low / Medium / High / Very High |
| `decade` | Derived: 2010s / 2020s |

**Total rows:** 1,611 | **Providers:** 20 | **Service types:** 4 | **Quarters:** 58

---

## Skills Demonstrated

### Python & Pandas
- Loading and inspecting a real published dataset
- Standardising text fields (stripping whitespace, normalising casing)
- Engineering derived columns: `complaint_rate_band`, `is_industry_avg`, `decade`
- Data quality validation: missing values, duplicates, range checks
- Exporting a clean, analysis-ready CSV

### SQL (PostgreSQL)
| File | Concepts |
|------|---------|
| 01_provider_overview | `GROUP BY`, `ROUND`, `RANK() OVER`, snapshot queries |
| 02_trend_analysis | `LAG()`, CTEs, `NULLIF`, rolling 4-quarter average |
| 03_provider_comparisons | Subqueries in `HAVING`, `CROSS JOIN`, gap vs benchmark |
| 04_case_when_analysis | `CASE WHEN` banding, year-pivot, improvement direction |
| 05_window_functions | `RANK()`, `ROW_NUMBER()`, `PARTITION BY`, `ROWS BETWEEN`, YoY `LAG` |
| 06_executive_summary | Provider scorecard, `JOIN` for BT vs industry, decade aggregation |

---

## Key Findings (Fixed Broadband)

- Broadband complaint rates have **fallen significantly** since 2011 — from 40 per 100k to under 10 by 2024
- **TalkTalk** has consistently generated the highest complaint rates among major providers
- **Plusnet and Sky** have historically performed close to or below the industry average
- **BT** has been broadly in line with the industry average since 2019, having improved considerably from its 2011 peak
- **Q1 quarters** tend to see slightly higher complaint volumes across providers

---

## How to Run

### Step 1 — Validate and enrich the cleaned data
```bash
python3 clean_data.py
```

### Step 2 — Load into PostgreSQL
Open `sql/00_setup_postgres.sql` in pgAdmin or psql, update the COPY file path to your local location, and run it.

### Step 3 — Run the analyses
Execute files `01` through `06` in order in pgAdmin or your SQL client.

---

## About

Built by **Swathi Ashokkumar** as part of a self-directed data analytics portfolio.  
MSc Data Science (Distinction) — Manchester Metropolitan University, 2024  
[LinkedIn](https://linkedin.com/in/swathi-ashokkumar) · [Portfolio](https://swathiash16.github.io)

---

*Data published by Ofcom under the Open Government Licence v3.0*
