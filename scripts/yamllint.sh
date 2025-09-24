#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/yamllint"
mkdir -p "$REPORT_DIR"

yamllint -f parsable . \
  > "$REPORT_DIR/report.txt" 2>&1
