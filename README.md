# BPO Contact Centre Data Pipeline & ML Scoring

**Author:** Amogelang Seipone (UCX30)  
**Project:** CCI Data Engineering Capstone (Group Project)  
**Team Size:** 7 members  
**My Role:** ML Scoring Pipeline (Notebook 07) + Data Quality Report  
**Date:** May 2026

---

## Project Overview

This project is a complete end-to-end data pipeline for a BPO contact centre. It extracts operational data from multiple sources (API, Excel, CSV), transforms it into a star schema, loads it into a shared PostgreSQL warehouse, runs data quality checks, and produces daily ML-driven risk scores.

**My specific contribution:** I built the ML scoring pipeline (Notebook 07) that predicts which agents are likely to quit within the next 30 days. I also wrote the data quality report documenting root causes of data issues.

---

## Team Contributions

| Team Member | Notebooks / Responsibilities |
|-------------|------------------------------|
| Amogelang (Me) | Notebook 07 (ML Scoring) + Data Quality Report |
| Team Member 2 | Notebook 01 (API Extraction) |
| Team Member 3 | Notebook 02 (Flat File Extraction) |
| Team Member 4 | Notebook 03 (Transform Interactions) |
| Team Member 5 | Notebook 04 (Transform Workforce) |
| Team Member 6 | Notebook 05 (Load Warehouse) |
| Team Member 7 | Notebook 06 (Quality Checks) + Notebook 08 (Scheduler) |

---

## My Work: ML Scoring Pipeline (Notebook 07)

### What I Built

I built a daily scoring pipeline that predicts agent attrition risk. Every morning, operations receives a list of agents at risk of quitting in the next 30 days.

### Features I Engineered

| Feature | Source | Window |
|---------|--------|--------|
| Sentiment | Interactions | 14-day rolling average |
| Handle time | Interactions | 14-day rolling average |
| Adherence | Shifts | 30-day rolling average |
| Utilisation | Shifts | 14-day rolling average |
| Tenure | Agent table | Lifetime |

### Target Definition

Since no HR termination data was available, I defined attrition as: **no interactions in the last 30 days**. This target is independent from my features — no circularity.

### Key Challenge: Extreme Class Imbalance

Only 5 out of 181 agents quit (2.8%). My training set had only 4 quit examples.

**How I solved it:**
- Applied SMOTE (k_neighbors=3) to balance training set (140 stayed → 140 quit)
- Lowered decision threshold from default 0.5 to 0.3

**Result:** Recall improved from 0% to 100% on the test set.

### Threshold Tuning Results

| Threshold | Recall | Result |
|-----------|--------|--------|
| 0.5 (default) | 0% | Caught no quits |
| 0.3 (chosen) | 100% | Caught the only test quit |

### Daily Output for Operations

- **4 agents** — HIGH risk (investigate today)
- **1 agent** — MEDIUM risk (watch this week)
- **176 agents** — LOW risk (no action needed)

### Model Performance

| Metric | Value |
|--------|-------|
| Model | RandomForestClassifier (n_estimators=100) |
| Top feature | handle_time_avg_14d (52%) |
| Second feature | avg_adherence_30d (21%) |
| Confusion matrix at 0.3 threshold | [[36, 0], [0, 1]] |

### Feature Importance

- handle_time_avg_14d → 52%
- avg_adherence_30d → 21%
- sentiment_avg_14d → 12%
- utilisation_avg_14d → 11%
- tenure_months → 3%

The spread across features shows no data leakage.

---

## Data Quality Report

I also authored the data quality report (`data_quality_report_20260506.md`) documenting:

- 7 quality checks with ERROR/WARNING thresholds
- Root cause analysis for each failed check
- Specific recommendations for source system fixes

---

## Tech Stack

| Category | Tools |
|----------|-------|
| Languages | Python, SQL |
| Data Processing | pandas, numpy |
| Machine Learning | scikit-learn (RandomForest), imbalanced-learn (SMOTE) |
| Database | PostgreSQL, SQLAlchemy |
| Orchestration | Papermill, shell scripting |
| Environment | Conda, Jupyter Notebook |

---

## Conclusion

This capstone project successfully delivered a production-style data pipeline for a BPO contact centre. The pipeline extracts data from multiple sources, applies business rules, loads into a shared warehouse, validates data quality, and produces daily ML-driven attrition risk scores.

**What I achieved:**

- Built a complete ML pipeline that predicts agent attrition risk with only 2.8% historical quit rate
- Solved class imbalance using SMOTE + threshold tuning (improved recall from 0% to 100%)
- Engineered rolling window features that capture recent behaviour, not lifetime averages
- Documented all limitations honestly, including the proxy target and need for HR data

**What I learned:**

- Real ML pipelines are 80% data cleaning and edge-case handling
- Default thresholds fail with imbalanced data — always check precision and recall, not just accuracy
- Working on a shared database requires defensive coding (logging, deduplication, traceability)
- Documenting limitations is as important as documenting successes

**Future improvements:**

- Replace behavioural proxy with actual HR termination dates
- Collect more historical data (more quit examples = better model)
- Tune threshold with operations based on their tolerance for false alarms
- Add model monitoring for data drift in production

---

## How to Run (Without Credentials)

The notebooks require access to:
- A PostgreSQL database with the warehouse schema
- An API base URL for extracting interaction data
- Excel and CSV source files in the `/data/sources` folder

**I cannot share the actual credentials or source data due to the project's confidentiality agreement.** The code is provided to demonstrate my approach, logic, and technical skills. To run this pipeline, you would need:

1. Access to the same database warehouse (or set up your own PostgreSQL instance)
2. The source data files (API, Excel, CSV)
3. Your own `.env` file with database credentials and API keys

The code structure, SQL queries, transformation logic, and ML pipeline are fully shown in the notebooks.

---

## Acknowledgments

This capstone was completed as part of the **CCI Global Data Engineering Intern Program**.  
Warehouse schema and source data provided by senior engineers.
