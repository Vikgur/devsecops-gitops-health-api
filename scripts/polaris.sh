#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/security/polaris"
mkdir -p "$REPORT_DIR"

polaris audit --output-format json \
  > "$REPORT_DIR/report.json"
