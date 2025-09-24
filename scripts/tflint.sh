#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/security/tflint"
mkdir -p "$REPORT_DIR"

tflint --recursive --format json \
  > "$REPORT_DIR/report.json"
