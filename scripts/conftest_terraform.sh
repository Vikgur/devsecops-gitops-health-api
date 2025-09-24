#!/usr/bin/env bash
set -euo pipefail

mkdir -p reports/devsecops_advanced/opa_conftest/terraform

conftest test opa_conftest_advanced/terraform/fixtures/ \
  --policy opa_conftest_advanced/terraform \
  --output table | tee reports/devsecops_advanced/opa_conftest/terraform/report.txt
