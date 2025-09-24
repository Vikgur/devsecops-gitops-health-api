#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/mypy"
mkdir -p "$REPORT_DIR"

mypy . \
  --pretty \
  --show-error-codes \
  > "$REPORT_DIR/report.txt" 2>&1
