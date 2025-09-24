#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/security/gitleaks"
mkdir -p "$REPORT_DIR"

gitleaks detect \
  --no-banner \
  --report-format json \
  --report-path "$REPORT_DIR/report.json"
