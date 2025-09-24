#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/isort"
mkdir -p "$REPORT_DIR"

isort . --check-only --diff \
  > "$REPORT_DIR/report.txt" 2>&1
