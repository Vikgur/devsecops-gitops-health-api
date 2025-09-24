#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/shellcheck"
mkdir -p "$REPORT_DIR"

find . -type f -name "*.sh" -print0 | xargs -0 shellcheck -f json \
  > "$REPORT_DIR/report.json" || true
