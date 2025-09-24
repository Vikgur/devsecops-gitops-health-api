#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/security/trivy/image"
mkdir -p "$REPORT_DIR"

IMAGE="${1:-}"
if [[ -z "$IMAGE" ]]; then
  echo "Usage: $0 <image:tag>"
  exit 1
fi

trivy image "$IMAGE" \
  --scanners vuln,secret,license \
  --ignorefile .trivyignore \
  --exit-code 1 \
  --format json \
  --output "$REPORT_DIR/report.json"
