#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/linting/helm"
mkdir -p "$REPORT_DIR"

docker compose config \
  > "$REPORT_DIR/compose_check.txt" 2>&1
