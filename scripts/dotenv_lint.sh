#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/dotenv-linter"
mkdir -p "$REPORT_DIR"

dotenv-linter . \
  > "$REPORT_DIR/report.txt" 2>&1
