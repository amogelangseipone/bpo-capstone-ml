#!/bin/bash
set -e  # exit immediately on any non-zero return

# ---------------------------------
# Conda (safe for cron)
# ---------------------------------
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate bpo_capstone


# RUN_DATE (default = today)

RUN_DATE=${1:-$(python -c 'from datetime import date; print(date.today().isoformat())')}
LOG="data/output/pipeline_run_log.txt"

mkdir -p data/output/executed

echo "============================================================" >> "$LOG"
echo "Pipeline start: $RUN_DATE $(date '+%T')" >> "$LOG"

run_nb() {
    local nb="$1"
    echo "STARTING: $nb $(date '+%T')" >> "$LOG"

    papermill "notebooks/${nb}.ipynb" \
              "data/output/executed/${nb}_${RUN_DATE}.ipynb" \
              -p run_date "$RUN_DATE"

    echo "PASSED: $nb $(date '+%T')" >> "$LOG"
}


# Sequential execution (01–07)

run_nb 01_extract_api
run_nb 02_extract_flat_files
run_nb 03_transform_interactions
run_nb 04_transform_workforce
run_nb 05_load_warehouse
run_nb 06_quality_checks
run_nb 07_ml_agent_attrition_risk   

echo "Pipeline end: $RUN_DATE $(date '+%T')" >> "$LOG"
exit 0
