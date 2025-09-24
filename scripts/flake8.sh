#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/flake8"
mkdir -p "$REPORT_DIR"

flake8 . --format=json \
  > "$REPORT_DIR/report.json" || true
