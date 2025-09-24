#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/eslint"
mkdir -p "$REPORT_DIR"

eslint . -f json \
  > "$REPORT_DIR/report.json" || true
