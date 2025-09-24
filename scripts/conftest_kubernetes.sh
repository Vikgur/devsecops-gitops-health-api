#!/usr/bin/env bash
set -euo pipefail

mkdir -p reports/devsecops_advanced/opa_conftest/kubernetes

# пример: проверяем helm template из charts/app/
helm template charts/app | \
conftest test - --policy opa_conftest_advanced/kubernetes \
  --output table | tee reports/devsecops_advanced/opa_conftest/kubernetes/report.txt
