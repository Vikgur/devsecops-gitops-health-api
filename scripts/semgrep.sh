#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/security/semgrep"
mkdir -p "$REPORT_DIR"

semgrep --config .semgrep \
  --json \
  --error \
  > "$REPORT_DIR/report.json"
