#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/helmfile"
mkdir -p "$REPORT_DIR"

helmfile lint \
  > "$REPORT_DIR/report.txt" 2>&1
