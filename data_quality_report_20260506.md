# Data Quality Report

**Intern:** Raveena Ramlakan - CX61
**Run date:** 2026-05-06
**Pipeline run start:** 2026-05-06 10:19:33

## Check Results

| Check | Result | Affected Rows | Notes |
|-------|--------|---------------|-------|
| 1. Volume vs 7‑day avg | SKIPPED | 0 | Insufficient history |
| 2. NULL interaction_id | PASS | 0 | - |
| 3. sla_met boolean/non-null | PASS | 0 | - |
| 4. adherence_pct 0.0–1.0 | WARNING | 8803 | No matching adherence data for interaction date 2025-03-31; fact_shift_adherence has data for 2026-03-29 |
| 5. No future timestamps | PASS | 0 | - |
| 6. Staging vs fact row count | FAIL | 5313 | Staging: 3490, Fact: 8803 |
| 7. UNKNOWN outcome ≤5% | PASS | 0 | 0.00% UNKNOWN |

## Root Cause Analysis

### Check 1 – Volume vs 7‑day average:
The check was skipped because there are fewer than three days of historical interaction data available for the batch date (2025‑03‑31). This is expected when the pipeline has been run only once or the warehouse contains a limited data window. No root cause in the source data.

### Check 4 – adherence_pct range:
All 8,803 rows triggered a warning. The adherence table fact_shift_adherence does contain data (with shift_date values such as 2026‑03‑29), but the interaction batch date is 2025‑03‑31. Because the dates do not align duue to the workforce dataset covering a completely different time period, no agent in the interaction batch could be matched to an adherence record. This is a temporal misalignment between the two source extracts: interactions are from March 2025, while workforce adherence is from March 2026. The downstream impact is that any model, dashboard, or metric relying on adherence will see entirely missing values for this batch, rendering scoring or utilisation analysis unreliable.

### Check 6 – Staging vs fact row count:
For the same interaction date (2025‑03‑31) the staging file contained 3,490 rows while the fact table held 8,803 rows – a discrepancy of 5,313 rows. This indicates either the staging file was regenerated after the load (overwriting the original), or the load step used a different version of the staging file (e.g., an older or merged file). Another possibility is that the load notebook inserted additional rows from another source. The traceability from the transform output to the warehouse is therefore broken, and auditors cannot confirm that every row in the warehouse originated from a single verified staging file.

All other checks (2, 3, 5, 7) passed without issue.

## Recommendations

### Check 4 (adherence_pct missing due to date mismatch):
The workforce and interactions source extracts must be aligned to cover the same time period. In this run, the interaction batch dated from March 2025 while the adherence data in the warehouse came from March 2026 – a gap of a full year. This prevented any agent from being matched to an adherence record, leaving the metric completely missing. The extraction processes should be coordinated so that both datasets reference the same target date or range, and a checkpoint should be introduced earlier in the pipeline to verify that the workforce extract date is consistent with the interaction extract date. If historical data is intentionally used, the team must agree on a common reference period and document it to avoid silent mismatches.

### Check 6 (staging‑to‑fact row count mismatch):
The discrepancy of 5,313 rows between the staging file and the fact table for the same interaction date indicates that the load step did not consume the exact file produced by the transform step. The most likely explanation is that the staging file was overwritten after the load, or the load used a different version of the file. To prevent this, the pipeline should be updated so that the load step records a snapshot of the staging file – its path, row count, and a content hash – immediately before inserting data into the warehouse. The quality check can then compare the warehouse row count against that recorded snapshot rather than re‑reading a potentially changed file. Additionally, the staging output area should be organised to keep historical parquet files (or move them to an archive after loading) so that the exact file used can always be audited.