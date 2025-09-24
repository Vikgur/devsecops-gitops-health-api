#!/usr/bin/env bash
set -euo pipefail

REPORT_DIR="reports/devsecops_advanced/security/trivy"
mkdir -p "$REPORT_DIR"

# Пример: подписываем образ, имя и тег передаются как аргументы
IMAGE="${1:-}"
if [[ -z "$IMAGE" ]]; then
  echo "Usage: $0 <image:tag>"
  exit 1
fi

cosign sign --key cosign.key "$IMAGE" \
  > "$REPORT_DIR/cosign_sign.txt" 2>&1
