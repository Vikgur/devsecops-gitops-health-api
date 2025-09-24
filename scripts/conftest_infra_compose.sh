#!/usr/bin/env bash
set -euo pipefail

mkdir -p reports/devsecops_advanced/opa_conftest/infra_compose

conftest test opa_conftest_advanced/infra_compose/fixtures/ \
  --policy opa_conftest_advanced/infra_compose/policies \
  --output table | tee reports/devsecops_advanced/opa_conftest/infra_compose/report.txt
