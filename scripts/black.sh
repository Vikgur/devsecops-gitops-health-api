#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/black"
mkdir -p "$REPORT_DIR"

black --check --diff . \
  > "$REPORT_DIR/report.txt" 2>&1
