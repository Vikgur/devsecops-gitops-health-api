#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/ansible-lint"
mkdir -p "$REPORT_DIR"

ansible-lint -p \
  --exclude venv \
  --exclude tests \
  --format json > "$REPORT_DIR/report.json"
