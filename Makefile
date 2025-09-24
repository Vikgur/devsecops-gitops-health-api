# === Pre-commit ===
pre-commit-run:
	pre-commit run --all-files

# === Python Linting ===
black:
	./scripts/black.sh

flake8:
	./scripts/flake8.sh

isort:
	./scripts/isort.sh

mypy:
	./scripts/mypy.sh

# === JS/TS/Frontend Linting ===
eslint:
	./scripts/eslint.sh

prettier:
	./scripts/prettier.sh

# === YAML / Shell / Dotenv / Ansible ===
yamllint:
	./scripts/yamllint.sh

shellcheck:
	./scripts/shellcheck.sh

dotenv:
	./scripts/dotenv_lint.sh

ansible-lint:
	./scripts/ansible-lint.sh

# === Helm ===
helm-lint:
	./scripts/helmfile_lint.sh

# === SAST ===
sast:
	./scripts/semgrep.sh

# === SCA ===
sca-fs:
	./scripts/trivy_fs.sh

sca-image:
	IMAGE=$(IMAGE) ./scripts/trivy_image.sh

# === Secrets & Leaks ===
leaks:
	./scripts/gitleaks.sh

# === Kubernetes Policies ===
k8s-policy:
	./scripts/polaris.sh
	./scripts/kubeconform.sh
	conftest test repos/*/k8s

# === IaC ===
iac:
	./scripts/checkov.sh
	./scripts/tflint.sh
	conftest test repos/*/terraform

# === Compose ===
compose:
	./scripts/compose_check.sh

# === Supply Chain Security ===
sign:
	IMAGE=$(IMAGE) ./scripts/cosign_sign.sh

verify:
	IMAGE=$(IMAGE) ./scripts/cosign_verify.sh

# === OPA/Conftest Policies ===
conftest-terraform:
	bash scripts/conftest_terraform.sh

conftest-kubernetes:
	bash scripts/conftest_kubernetes.sh

conftest-ansible:
	bash scripts/conftest_ansible.sh

conftest-helm:
	bash scripts/conftest_helm.sh

conftest-infra-compose:
	bash scripts/conftest_helm.sh

conftest-all: conftest-terraform conftest-kubernetes conftest-ansible conftest-helm conftest-infra-compose

# === Aggregate Targets ===
lint: black flake8 isort mypy eslint prettier yamllint shellcheck dotenv ansible-lint helm-lint
security: sast sca-fs sca-image leaks k8s-policy iac compose
all: pre-commit-run lint security
opa: conftest-all
