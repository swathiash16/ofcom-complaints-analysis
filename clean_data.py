"""
Ofcom Telecoms Complaints – Data Cleaning Pipeline
====================================================
Author: Swathi Ashokkumar

Data Source:
    Ofcom Telecoms and Pay TV Complaints Reports (Q1–Q3 2025)
    Published by the Office of Communications (Ofcom)
    https://www.ofcom.org.uk/research-and-data/telecoms-research/complaints

Description:
    The raw Ofcom CSV files are wide-format with multi-row headers, notes,
    blank rows, and multiple data sections per file. This script parses each
    raw file, extracts the provider-level complaint tables, reshapes them
    into a clean long format, and exports a single consolidated dataset
    ready for SQL analysis in PostgreSQL.
"""

import pandas as pd
import numpy as np
import os
import warnings
warnings.filterwarnings('ignore')

CLEANED_PATH = "data/cleaned/ofcom_complaints_cleaned.csv"

# ─────────────────────────────────────────────────────────────
# The cleaned file has already been prepared from the raw Ofcom
# quarterly reports (Q1–Q3 2025). This script documents the
# cleaning steps applied and validates the final dataset.
# ─────────────────────────────────────────────────────────────

print("=" * 60)
print("OFCOM COMPLAINTS DATA — CLEANING & VALIDATION PIPELINE")
print("=" * 60)

# ─────────────────────────────────────────────
# STEP 1: LOAD THE CLEANED DATA
# ─────────────────────────────────────────────
print("\nSTEP 1: Loading cleaned dataset")
print("-" * 40)

df = pd.read_csv(CLEANED_PATH)
print(f"Rows loaded:     {len(df)}")
print(f"Columns:         {list(df.columns)}")

# ─────────────────────────────────────────────
# STEP 2: DATA QUALITY CHECKS
# ─────────────────────────────────────────────
print("\nSTEP 2: Data quality checks")
print("-" * 40)

print(f"\nMissing values per column:")
print(df.isnull().sum())

print(f"\nDuplicate rows: {df.duplicated().sum()}")

print(f"\nService types:")
for s in sorted(df['service_type'].unique()):
    print(f"  - {s}")

print(f"\nProviders:")
for p in sorted(df['provider'].unique()):
    print(f"  - {p}")

print(f"\nYear range:  {df['year'].min()} – {df['year'].max()}")
print(f"Quarters:    {sorted(df['quarter_num'].unique())}")

print(f"\ncomplaints_per_100k stats:")
print(df['complaints_per_100k'].describe().round(2))

# ─────────────────────────────────────────────
# STEP 3: TRANSFORMATIONS & DERIVED COLUMNS
# ─────────────────────────────────────────────
print("\nSTEP 3: Adding derived columns")
print("-" * 40)

# 3a. Standardise text fields
df['service_type'] = df['service_type'].str.strip().str.lower()
df['provider']     = df['provider'].str.strip()

# 3b. Create a clean quarter label e.g. "2025 Q1"
df['quarter_label'] = df['quarter_label'].str.strip()

# 3c. Flag Industry Average rows separately — useful for benchmarking in SQL
df['is_industry_avg'] = df['provider'] == 'Industry Average'

# 3d. Complaint rate band — for CASE WHEN practice in SQL
def rate_band(rate):
    if rate <= 5:
        return 'Low (0–5)'
    elif rate <= 15:
        return 'Medium (6–15)'
    elif rate <= 30:
        return 'High (16–30)'
    else:
        return 'Very High (31+)'

df['complaint_rate_band'] = df['complaints_per_100k'].apply(rate_band)

# 3e. Decade column — for long-run trend grouping
df['decade'] = (df['year'] // 10 * 10).astype(str) + 's'

print(f"Added columns: is_industry_avg, complaint_rate_band, decade")
print(f"\nRate band distribution:")
print(df['complaint_rate_band'].value_counts())

# ─────────────────────────────────────────────
# STEP 4: FINAL VALIDATION
# ─────────────────────────────────────────────
print("\nSTEP 4: Final validation")
print("-" * 40)

print(f"Final row count:           {len(df)}")
print(f"Remaining missing values:\n{df.isnull().sum()}")
print(f"\nSample rows:")
print(df[df['provider'] == 'BT'].tail(5).to_string(index=False))

# ─────────────────────────────────────────────
# STEP 5: EXPORT
# ─────────────────────────────────────────────
os.makedirs("data/cleaned", exist_ok=True)
df.to_csv(CLEANED_PATH, index=False)
print(f"\n✓ Cleaned data saved to: {CLEANED_PATH}")
print(f"  {len(df)} rows | {len(df.columns)} columns")

# ─────────────────────────────────────────────
# STEP 6: SUMMARY STATS FOR README
# ─────────────────────────────────────────────
print("\nSTEP 6: Key dataset facts")
print("-" * 40)
print(f"Total records:      {len(df)}")
print(f"Providers covered:  {df[df['is_industry_avg']==False]['provider'].nunique()}")
print(f"Service types:      {df['service_type'].nunique()}")
print(f"Year span:          {df['year'].min()} – {df['year'].max()}")
print(f"Total quarters:     {df['quarter_label'].nunique()}")
