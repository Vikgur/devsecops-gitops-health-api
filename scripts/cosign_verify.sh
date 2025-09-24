#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/security/trivy"
mkdir -p "$REPORT_DIR"

# Пример: проверяем подпись образа
IMAGE="${1:-}"
if [[ -z "$IMAGE" ]]; then
  echo "Usage: $0 <image:tag>"
  exit 1
fi

cosign verify --key cosign.pub "$IMAGE" \
  > "$REPORT_DIR/cosign_verify.txt" 2>&1
