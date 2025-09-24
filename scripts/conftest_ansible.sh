#!/usr/bin/env bash
set -euo pipefail

mkdir -p reports/devsecops_advanced/opa_conftest/ansible

conftest test opa_conftest_advanced/ansible/fixtures/ \
  --policy opa_conftest_advanced/ansible \
  --output table | tee reports/devsecops_advanced/opa_conftest/ansible/report.txt
