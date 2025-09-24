#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/security/checkov"
mkdir -p "$REPORT_DIR"

checkov \
  --framework terraform,kubernetes \
  --config-file .checkov.yaml \
  --output json \
  --compact \
  -d . > "$REPORT_DIR/report.json"
