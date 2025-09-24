#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/security/kubeconform"
mkdir -p "$REPORT_DIR"

kubeconform -summary -output json \
  -strict \
  -ignore-missing-schemas \
  -skip CustomResourceDefinition \
  -kubernetes-version 1.29.0 \
  ./ \
  > "$REPORT_DIR/report.json"
