#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/security/trivy/fs"
mkdir -p "$REPORT_DIR"

trivy fs . \
  --scanners vuln,secret,license \
  --ignorefile .trivyignore \
  --format json \
  --output "$REPORT_DIR/report.json"
