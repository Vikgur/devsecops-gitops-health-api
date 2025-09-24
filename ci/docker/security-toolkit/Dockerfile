FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /toolkit

# Базовые пакеты
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl wget unzip tar git python3 python3-pip python3-venv \
    jq make ca-certificates gnupg lsb-release npm \
    && rm -rf /var/lib/apt/lists/*

# === Общие линтеры ===
RUN pip install dotenv-linter yamllint
RUN apt-get update && apt-get install -y --no-install-recommends shellcheck

# === Secrets & Policy ===
RUN wget -q https://github.com/gitleaks/gitleaks/releases/download/v8.18.4/gitleaks_8.18.4_linux_x64.tar.gz \
    && tar xzf gitleaks_8.18.4_linux_x64.tar.gz -C /usr/local/bin gitleaks
RUN wget -q https://github.com/open-policy-agent/conftest/releases/download/v0.52.0/conftest_0.52.0_Linux_x86_64.tar.gz \
    && tar xzf conftest_0.52.0_Linux_x86_64.tar.gz -C /usr/local/bin
RUN wget -q https://github.com/FairwindsOps/polaris/releases/download/7.0.1/polaris_linux_amd64.tar.gz \
    && tar xzf polaris_linux_amd64.tar.gz -C /usr/local/bin polaris

# === IaC Security ===
RUN wget -q https://github.com/terraform-linters/tflint/releases/download/v0.53.0/tflint_linux_amd64.zip \
    && unzip tflint_linux_amd64.zip -d /usr/local/bin
RUN pip install checkov
RUN wget -q https://github.com/yannh/kubeconform/releases/download/v0.6.7/kubeconform-linux-amd64.tar.gz \
    && tar xzf kubeconform-linux-amd64.tar.gz -C /usr/local/bin kubeconform

# === SAST & SCA ===
RUN pip install semgrep
RUN wget -q https://github.com/aquasecurity/trivy/releases/download/v0.55.2/trivy_0.55.2_Linux-64bit.tar.gz \
    && tar xzf trivy_0.55.2_Linux-64bit.tar.gz -C /usr/local/bin trivy

# === Helm ===
RUN curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
RUN wget -q https://github.com/roboll/helmfile/releases/download/v0.155.0/helmfile_linux_amd64.tar.gz \
    && tar xzf helmfile_linux_amd64.tar.gz -C /usr/local/bin

# === Ansible ===
RUN pip install ansible ansible-lint

# === Python ===
RUN pip install flake8 mypy isort

# === Frontend ===
RUN npm install -g prettier

# === Supply Chain ===
RUN wget -q https://github.com/sigstore/cosign/releases/download/v2.2.4/cosign-linux-amd64 \
    -O /usr/local/bin/cosign && chmod +x /usr/local/bin/cosign

ENTRYPOINT ["/bin/bash"]
