#!/usr/bin/env bash
set -euo pipefail

mkdir -p reports/devsecops_advanced/opa_conftest/helm

conftest test opa_conftest_advanced/helm/fixtures/ \
  --policy opa_conftest_advanced/helm \
  --output table | tee reports/devsecops_advanced/opa_conftest/helm/report.txt
