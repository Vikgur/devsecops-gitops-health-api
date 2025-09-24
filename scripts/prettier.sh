#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/prettier"
mkdir -p "$REPORT_DIR"

prettier --check "**/*.{js,ts,jsx,tsx,css,scss,html,json,md,yaml,yml}" \
  > "$REPORT_DIR/report.txt" 2>&1
