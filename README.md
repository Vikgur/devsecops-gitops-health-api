# Оглавление

- [О проекте](#о-проекте)  
- [Архитектура](#архитектура)  
  - [ci](#ci)
    - [github-actions/workflows](#github-actionsworkflows)  
    - [docker/security-toolkit/Dockerfil](#dockersecurity-toolkitdockerfile)
  - [devsecops_advanced/](#devsecops_advanced)  
    - [Почему именно эти инструменты](#почему-именно-эти-инструменты)  
  - [opa_conftest_advanced/](#opa_conftest_advanced)  
  - [reports/](#reports)  
  - [reports_ci_example/](#reports_ci_example)  
    - [Как читать отчёты](#как-читать-отчёты)  
    - [Пример найденной уязвимости](#пример-найденной-уязвимости)  
  - [scripts/](#scripts)  
  - [.pre-commit-config.yaml](#pre-commit-configyaml)  
- [Все связанные репозитории](#все-связанные-репозитории)  
  - [Основной монорепо](#основной-монорепо)  
  - [Репозитории по разделениям](#репозитории-по-разделениям)  
- [Makefile](#makefile)  
  - [Примеры запуска](#примеры-запуска)  
- [Интеграция DevSecOps в CI](#интеграция-devsecops-в-ci)  
  - [Базовый DevSecOps-пайплайн](#базовый-devsecops-пайплайн)  
  - [Расширенный DevSecOps-пайплайн](#расширенный-devsecops-пайплайн)  
- [OWASP Top 10 и CWE 25 маппинг](#owasp-top-10-и-cwe-25-маппинг)  
  - [OWASP Top 10](#owasp-top-10)  
  - [CWE Top 25](#cwe-top-25)  
  - [Аналитика и усиление проекта](#аналитика-и-усиление-проекта)  

---

# О проекте

Данный репозиторий — демонстрационная витрина встраивания **end-to-end DevSecOps-практик**, охватывающих безопасность, анализ и верификацию цепочки поставки для микросервисного веб-приложения [`health-api`](https://github.com/vikgur/e2e-gitops-deploy-pattern-health-api).

Репозиторий является **DevSecOps-надстройкой** над монорепозиторием [**e2e-gitops-deploy-pattern-health-api**](https://github.com/Vikgur/e2e-gitops-deploy-pattern-health-api) и включает проверки для всех [репозиториев проекта](#все-связанные-репозитории).  
Для удобства реализована инфраструктурная обвязка: [27 скриптов](#scripts), объединённых в [Makefile](#makefile), что позволяет запускать полный набор проверок одной командой.  

В проекте представлен современный стек DevSecOps-практик:  

- [**Linting и Security**](#devsecops_advanced)  
  Подобраны инструменты по принципу best practices: от линтинга кода и инфраструктуры до статического анализа и анализа уязвимостей зависимостей.  
  Для каждого инструмента зафиксировано обоснование выбора и сравнение с аналогами.

- [**OPA/Conftest (policy-as-code)**](#opa_conftest_advanced)  
  Внедрено полное покрытие политик для Terraform, Kubernetes, Helm, Ansible, Infra_compose как в CI/CD, так и при локальной разработке.  
  Это обеспечивает единый централизованный контроль и предотвращает попадание небезопасных или некорректных манифестов в продакшн уже на этапе написания кода.  

- [**Маппинг OWASP Top 10 и CWE Top 25**](#owasp-top-10-и-cwe-25-маппинг)  
  Выполнена детализация соответствия каждого внедрённого инструмента к ключевым классам уязвимостей.  
  Это показывает, какие риски покрываются стеком DevSecOps и обеспечивает прозрачность для аудиторов.  

В проекте учтены ключевые направления **DevSecOps** и безопасности:

- **SCA (Software Composition Analysis):** анализ зависимостей и контейнерных образов (Trivy).  
- **SAST (Static Application Security Testing):** статический анализ Python/JS/IaC (Semgrep, Flake8, MyPy, ESLint).  
- **Secrets & Leaks:** поиск утечек и секретов (Gitleaks).  
- **IaC Security:** проверки Terraform, Kubernetes, Ansible (Checkov, TFLint, Ansible-lint, Kubeconform).  
- **Policy-as-Code:** контроль соблюдения правил безопасности и best practices (OPA/Conftest, Polaris).  
- **Linting & Code Quality:** автоформатирование и статическая валидация кода (Black, Isort, Prettier, Shellcheck, Yamllint, Dotenv-linter).  
- **Supply Chain Security:** подпись и проверка контейнерных образов (Cosign).  
- **Observability Security Practices:** логирование и контроль отклонений локально и в CI/CD.  

---

# Архитектура

## ci/

### github-actions/workflows/

Папка с пайплайнами GitHub Actions.  
Содержит:

- `ci-deploy-devsecops-advanced.yml` — продвинутые DevSecOps блоки (линтинг, сканы, политики, отчёты).  
- `release-image-advanced.yml` — подпись и верификация образов из GHCR через Cosign keyless (OIDC GitHub Actions) и supply chain gate для CD.  

#### CI: Текущая реализация и оптимизация

Сейчас в CI для наглядности портфолио **каждый раннер отдельно скачивает и устанавливает инструменты** (`curl/wget/tar`).  
Это даёт гибкость, но увеличивает время прогонов и может приводить к разным версиям утилит.  

**Оптимизация (best practice):** собрать единый `security-toolkit` Docker-образ со всеми DevSecOps- и линтинг-инструментами.  
Такой подход обеспечивает:
- единые версии инструментов,  
- ускорение CI (образ подтягивается один раз и используется повторно),  
- упрощение пайплайнов.  

**GitHub vs GitLab:**
- **GitHub Actions** — актуально: общий Docker-кэш на workflow, образ скачивается один раз.  
- **GitLab Shared Runners** — неактуально: каждая job запускается на новой VM, кэш не сохраняется, проще ставить утилиты внутри job.  
- **GitLab Self-hosted Runners** — актуально: общий Docker-кэш, использование единого образа ускоряет и фиксирует версии.  

### docker/security-toolkit/Dockerfile

Для ускорения CI и унификации версий инструментов собран единый образ `security-toolkit`.
Он включает полный стек DevSecOps и линтинга, используемый в проекте.

**Dockerfile:** [ci/docker/security-toolkit/Dockerfile](ci/docker/security-toolkit/Dockerfile)

#### Состав образа

* **Общие линтеры:** Dotenv Linter, YAML Lint, Shellcheck
* **Secrets & Policy:** Gitleaks, Conftest (OPA), Polaris
* **IaC Security:** TFLint, Checkov, Kubeconform
* **SAST & SCA:** Semgrep, Trivy (FS/Image/Config scan)
* **Helm:** Helm Lint, Helmfile Lint
* **Ansible:** Ansible Lint
* **Python:** Flake8, MyPy, Isort
* **Frontend:** Prettier
* **Supply Chain:** Cosign (OIDC keyless signing)

**Пример сборки и публикации образа в GHCR:**

```bash
docker build -t ghcr.io/<org>/security-toolkit:latest -f ci/docker/security-toolkit/Dockerfile .
docker push ghcr.io/<org>/security-toolkit:latest
```

#### Пример использования в CI

```yaml
jobs:
  terraform-conftest:
    runs-on: ubuntu-latest
    container: ghcr.io/<org>/security-toolkit:latest
    steps:
      - uses: actions/checkout@v4
      - run: conftest test terraform/ --policy conftest/terraform/policies
```

## devsecops_advanced/

Конфиги всех linting/security инструментов проекта.

**linting**

- `ansible-lint/` — lint Ansible-ролей  
- `black/` — автоформатирование Python-кода  
- `dotenv-linter/` — валидация `.env` файлов  
- `eslint/` — lint JavaScript/TypeScript  
- `flake8/` — статический анализ Python  
- `helm/` — lint Helm-чартов  
- `helmfile/` — проверка Helmfile  
- `isort/` — сортировка импортов Python  
- `mypy/` — статическая типизация Python  
- `prettier/` — автоформатирование JS/TS/Markdown  
- `shellcheck/` — анализ bash-скриптов  
- `yamllint/` — проверка YAML  

**security**

- `checkov/` — сканы IaC (Terraform, Kubernetes)  
- `gitleaks/` — найденные секреты/утечки  
- `kubeconform/` — результаты валидации CRD  
- `polaris/` — отчёты best practices для Kubernetes  
- `semgrep/` — результаты SAST  
- `tflint/` — статический анализ Terraform  
- `trivy/` — SCA файлов и образов 

### Почему именно эти инструменты

**Linting (качество кода и инфраструктуры)**  
- **ansible-lint** — стандарт для Ansible (аналоги: `yamllint`, `flake8-ansible` — не покрывают Ansible best practices).  
- **black** — строгий автоформаттер Python (аналоги: `autopep8`, `yapf` — менее строгие, разнобой стилей).  
- **dotenv-linter** — валидатор `.env` (аналоги: `check-env`, `env-linter` — слабая поддержка, мало правил).  
- **eslint** — лидер для JS/TS (аналоги: `jshint`, `jscs` — устарели, хуже экосистема).  
- **flake8** — лёгкий Python-линтер (аналоги: `pylint`, `pycodestyle` — медленнее, слишком строгие, неудобны в CI).  
- **helm lint** — встроенный Helm-чек (аналог: `kubeval` — не понимает шаблоны Helm).  
- **helmfile lint** — единственный инструмент для Helmfile (аналогов нет, кроме `helm lint`).  
- **isort** — сортировка импортов Python (аналог: порядок в `black` — ограниченный, не гибкий).  
- **mypy** — статическая типизация Python (аналог: `pyright` — лучше с TS, но хуже поддержка Python 3.x).  
- **prettier** — форматирование JS/TS/Markdown (аналог: `eslint --fix` — слабее, требует настройки).  
- **shellcheck** — анализ bash-скриптов (аналог: `bashate` — ограниченный набор правил).  
- **yamllint** — лучший YAML-линтер (аналог: `kubeval` — проверяет схему, но не стиль и читаемость).  

**Security (DevSecOps-сканеры)**  
- **checkov** — лидер в IaC (аналоги: `tfsec`, `terrascan` — меньше политик, слабее поддержка Kubernetes).  
- **gitleaks** — быстрый поиск секретов (аналоги: `trufflehog`, `detect-secrets` — больше ложных срабатываний, медленнее).  
- **kubeconform** — строгая валидация CRD (аналог: `kubeval` — хуже работа с custom CRD).  
- **polaris** — best practices Kubernetes (аналог: `kubescape` — больше про runtime, не linting).  
- **semgrep** — универсальный SAST (аналоги: `bandit`, `sonarqube` — ограничен Python или требует сервер).  
- **tflint** — анализ Terraform (аналог: `terraform validate` — проверяет только синтаксис).  
- **trivy** — универсальный SCA (аналоги: `grype`, `anchore` — медленнее, хуже поддержка SBOM/secret scan).  

## opa_conftest_advanced/

**OPA/Conftest** — это механизм policy-as-code.  
В проекте используется для проверки, что инфраструктура и манифесты соответствуют обязательным правилам безопасности и best practices ещё до применения.  
Таким образом, политики фиксируют «контракт качества» и предотвращают ошибки на уровне CI/CD.  

Конфиги всех политик **OPA/Conftest** проекта:

- `ansible/` — правила для Ansible-плейбуков  
- `kubernetes/` — политики для манифестов Kubernetes  
- `terraform/` — политики для Terraform IaC  
- `helm/` — политики для Helm values (pre-render)  

## reports/

Директория-заготовка для отчётов и артефактов сканирования локально и в CI.

- `devsecops_advanced` — отчёты по линтерам и безопасности.
- `opa_conftest_advanced/` — отчёты по политикам **OPA/Conftest** (policy-as-code):

## reports_ci_example/

В данной директории собраны **примеры отчётов DevSecOps-инструментов** из реального прогона CI монорепозитория:

- `helm-semgrep-report` — **SAST (статический анализ кода)** — Semgrep  
- `backend-trivy-image-report` — **SCA (анализ зависимостей и образов)** — Trivy Image  
- `infra-gitleaks-report` — **Secrets (поиск утечек секретов)** — Gitleaks  
- `helm-polaris-report` — **Policy-as-Code (валидация Kubernetes-манифестов)** — Polaris

### Как читать отчёты 

Во всех отчётах важно находить **точку привязки к проблеме** — файл, строку или пакет.  
Ниже ориентиры для каждого типа сканера:

- **SAST (Semgrep, helm-semgrep-report.zip)**  
  - Поля: `path`, `start.line`, `end.line`, `rule_id`  
  - Показывают конкретный файл и строки с уязвимым кодом/шаблоном.

- **SCA (Trivy Image, backend-trivy-image-report.zip)**  
  - Поля: `PkgName`, `InstalledVersion`, `VulnerabilityID` (CVE), `Severity`  
  - Указывают на уязвимые пакеты в образе или зависимостях приложения.

- **Secrets (Gitleaks, infra-gitleaks-report.zip)**  
  - Поля: `file`, `line`, `secret`, `rule_id`  
  - Отмечают утёкшие секреты в конфигурациях, `.env`, Terraform/Helm файлах.

- **Policy-as-Code (Polaris, helm-polaris-report.zip)**  
  - Поля: `ResourceName`, `ResourceKind`, `Message`  
  - Указывают на небезопасные или некорректные Kubernetes-ресурсы (нет probes, нет limits, hostPath и т.д.).

> Общий принцип: всегда искать поля, которые связывают проблему с **файлом/строкой/ресурсом**, и использовать их для исправления.

### Пример найденной уязвимости

![Gitleaks fail](screenshots/gitleaks_exit_code_1.png)  

## scripts/

Все проверки централизованно стандартизированы и при необходимости подключаются в CI-job’ы. Скрипты выполняют роль унифицированной обёртки для всех инструментов DevSecOps.  
Они обеспечивают:

- **Единообразный запуск** инструментов как локально, так и в CI  
- **Унификацию аргументов и путей** для всех проверок  
- **Сохранение логов и отчётов** в директории `reports/devsecops_advanced` и `opa_conftest_advanced`  

Все скрипты сохраняют отчёты в папку `reports/`

**Назначение:**

- `ansible-lint.sh` — линтинг Ansible ролей и плейбуков  
- `black.sh` — автоформатирование Python  
- `checkov.sh` — анализ IaC (Terraform/Kubernetes)  
- `compose_check.sh` — проверка `docker compose config` 
- `conftest_ansible.sh` — проверка Ansible-плейбуков по OPA/Conftest политикам  
- `conftest_helm.sh` — проверка Helm values (pre-render) по OPA/Conftest политикам  
- `conftest_infra_compose.sh` — проверка **Docker Compose файлов** по политикам OPA/Conftest  
- `conftest_kubernetes.sh` — проверка Kubernetes-манифестов (post-render) по OPA/Conftest политикам  
- `conftest_terraform.sh` — проверка Terraform IaC по OPA/Conftest политикам  
- `cosign_sign.sh` — подпись контейнеров  
- `cosign_verify.sh` — проверка подписей контейнеров  
- `dotenv_lint.sh` — валидация `.env` файлов  
- `eslint.sh` — линтинг JavaScript/TypeScript  
- `flake8.sh` — статический анализ Python  
- `gitleaks.sh` — поиск секретов  
- `helmfile_lint.sh` — проверка Helm-чартов  
- `isort.sh` — сортировка Python-импортов  
- `kubeconform.sh` — валидация CRD/схем  
- `mypy.sh` — проверка типов Python  
- `polaris.sh` — best practices Kubernetes  
- `prettier.sh` — автоформатирование JS/TS/HTML/CSS  
- `semgrep.sh` — SAST (Semgrep)  
- `shellcheck.sh` — статический анализ shell-скриптов  
- `tflint.sh` — статический анализ Terraform  
- `trivy_fs.sh` — SCA файловой системы  
- `trivy_image.sh` — SCA контейнерных образов  
- `yamllint.sh` — линтинг YAML  

## .pre-commit-config.yaml

Запускает все локальные проверки перед коммитом:  
- Python: `black`, `flake8`, `isort`, `mypy`  
- JS/TS/HTML/CSS: `eslint`, `prettier`  
- YAML: `yamllint`  
- Shell: `shellcheck`  
- Ansible: `ansible-lint`  
- Dotenv: `dotenv-linter`  
- Security & Infra: локальные скрипты (`semgrep`, `trivy_fs`, `gitleaks`, `polaris`, `kubeconform`, `helmfile-lint`, `checkov`, `tflint`, `compose-check`)  

Таким образом, все базовые DevSecOps-проверки выполняются ещё до CI.  

---

# Все связанные репозитории 

## Основной монорепо

[**e2e-gitops-deploy-pattern-health-api**](https://github.com/Vikgur/e2e-gitops-deploy-pattern-health-api)

Текущий репозиторий является DevSecOps надстройкой над монорепо, объединяя проверки по всем репозиториям проекта.

## Репозитории по разделениям

**Infrastructure / DevOps**  
- [terraform-terragrunt-yandex-cloud-health-api](https://github.com/Vikgur/terraform-terragrunt-yandex-cloud-health-api) — создание облачных ресурсов (VPC, VM, k8s-кластер) в Yandex Cloud для Prod и Stage.  
- [ansible-gitops-bootstrap-health-api](https://github.com/vikgur/ansible-gitops-bootstrap-health-api) → установка Argo CD с гибким доступом (SSO через OIDC/Dex или admin с bcrypt).  
- [argocd-config-health-api](https://github.com/vikgur/argocd-config-health-api) → системный конфиг Argo CD (ConfigMap, Repos, Projects, RBAC, Notifications).  
- [gitops-argocd-platform-health-api](https://github.com/vikgur/gitops-argocd-platform-health-api) → базовые платформенные сервисы (argo-rollouts, argocd-image-updater, ingress-nginx, cert-manager, external-secrets, monitoring, policy-engine).  
- [helm-blue-green-canary-gitops-health-api](https://github.com/vikgur/helm-blue-green-canary-gitops-health-api) → «боевые» чарты и values для dev/stage/prod; стратегии деплоя через Argo Rollouts (Blue/Green, Canary).  
- [gitops-apps-health-api](https://github.com/vikgur/gitops-apps-health-api) → конкретные приложения (stage/prod); Application для деплоя backend, frontend и nginx из helm-blue-green-canary-gitops-health-api.  
- [ci-gitops-health-api](https://github.com/vikgur/ci-gitops-health-api) → CI/CD пайплайны: сборка, сканирование и подписание контейнеров, обновление тегов в `gitops-apps-health-api`.  
- [bash-scripts-gitops-health-api](https://github.com/Vikgur/bash-scripts-gitops-health-api) — bash-скрипты для деплоя и автоматизации  
- [k8s-local-minikube-health-api](https://github.com/Vikgur/k8s-local-minikube-health-api) — локальный запуск MVP в Minikube  
- [infra-docker-compose-health-api](https://github.com/Vikgur/prod-ready-dockerized-microservice-stack) — локальная инфраструктура (18 контейнеров)  

**Приложение**  
- [backend-health-api](https://github.com/Vikgur/health-api-for-microservice-stack) — Flask backend  
- [frontend-health-api-ui](https://github.com/Vikgur/health-api-ui-for-microservice-stack) — React/Vite frontend  

**Е2Е-тесты**  
- [e2e-tests-health-api](https://github.com/Vikgur/e2e-tests-health-api-for-microservice-stack) — E2E тесты (Pytest + Allure)  

---

# Makefile

В репозитории создан **витринный Makefile** для демонстрации запуска проверок.
Он показывает, как можно централизованно управлять линтингом и DevSecOps-проверками.
Можно выполнить полный прогон или запустить отдельные цели.

Внутри make-целей вызываются скрипты из scripts/, а не голые команды.

## Примеры запуска

**Прогон всех локальных проверок:**

```bash
make pre-commit-run
```

**Раздельно:**

* `make sast`        — Semgrep (SAST: статический анализ кода)
* `make yamllint`    — Yamllint (проверка YAML-конфигов)
* `make leaks`       — Gitleaks (поиск секретов)

---

# Интеграция DevSecOps в CI

В реальном CI (`health-api`) реализована демонстрационная **базовая версия** (часть проверок были упрощены для оптимизации скорости).  
В текущем репозитории показан **расширенный DevSecOps-пайплайн уровня прод**, включающий полный стек проверок и supply chain-гейты.  

## Базовый DevSecOps-пайплайн

### Стадии

- **CI backend**  
  Тесты, pre-commit, black, сборка, Semgrep, Trivy FS, Trivy image, cosign, image push  

- **CI frontend**  
  Сборка, Semgrep, Trivy FS, Trivy image, cosign, image push  

- **E2E tests**  
  pre-commit, black  

- **Infra validation**  
  dotenv-linter, yamllint, shellcheck, gitleaks  

- **Helm validation**  
  yamllint, shellcheck, dotenv-linter, gitleaks, kubeconform, helmfile lint, Semgrep, Trivy, Polaris  

### Release образов

- **Stage**  
  Образы получают тег `stage-<shortsha>` (уникально для каждого коммита).  
  Argo Image Updater отслеживает новые версии, историю можно сопоставить с SHA.  

- **Prod**  
  Только по git-тегу `v*`, образы пушатся с фиксированным `:version`.  

### Production deploy (Argo CD)

- **Stage**  
  auto-sync, каждое обновление `stage-<sha>` автоматически разворачивается.  

- **Prod**  
  sync по релизным тегам `v*`; включён ручной gate (e2e-тесты, approve в CI), после чего Argo CD применяет auto-sync.  

### Успешный прогон

![CI](screenshots/ci.png)  

### Артефакты

DevSecOps артефакты:

- **backend-trivy-fs-report** — результаты Trivy FS-сканирования исходников backend  
- **backend-trivy-image-report** — результаты Trivy image-сканирования backend-образа  
- **e2e-trivy-fs-report** — результаты Trivy FS-сканирования e2e-тестов  
- **frontend-trivy-fs-report** — результаты Trivy FS-сканирования исходников frontend  
- **frontend-trivy-image-report** — результаты Trivy image-сканирования frontend-образа  
- **gitleaks-report** — результаты поиска секретов (Gitleaks)  

![CI](screenshots/ci_artifacts.png)  

### Cтек инструментов

| Категория              | Инструмент              | Назначение                                               |
|------------------------|-------------------------|---------------------------------------------------------|
| Supply chain security  | Cosign (key)           | Подпись и верификация образов (stage/prod)              |
| Secrets & leaks        | Gitleaks                | Поиск утечек и секретов                                 |
| SAST                   | Semgrep                 | Статический анализ Python/JS/IaC                        |
| SCA                    | Trivy FS/Image          | Анализ уязвимостей в исходниках и Docker-образах        |
| K8s Best Practices     | Polaris                 | Проверка Helm-манифестов                                |
| Schema Validation      | Kubeconform             | Валидация CRD (ArgoCD, Rollouts)                        |
| Helm                   | Helm lint (skipped) Helmfile lint           | Проверка Helmfile                                       |
| YAML style             | Yamllint                | Единый стиль YAML                                       |
| Bash                   | Shellcheck              | Анализ bash-скриптов                                    |
| Env files              | Dotenv-linter           | Валидация `.env`                                        |
| Compose configs        | docker-compose          | Проверка `docker compose config`                        |
| Backend Linters        | Black, Pre-commit       | Форматирование и базовые проверки Python backend         |
| Frontend Linters       | ESLint (skipped), Pre-commit (skipped)      | Стиль и форматирование frontend                         |
| E2E Tests Linters      | Black, Pre-commit       | Форматирование и проверки e2e-тестов                    |

## Расширенный DevSecOps-пайплайн

В реальном CI уже внедрена основная часть DevSecOps-проверок.  
Для выхода на **расширенный DevSecOps-пайплайн** дополнительно реализовано:

- **Trivy (расширенный режим)**  
  - Включено сканирование лицензий и секретов: `--scanners vuln,secret,license`.  
  - Используется `.trivyignore` для централизованных исключений.  
  - Генерируются SBOM (CycloneDX): `reports/trivy/*-trivy-sbom.json`.  
  - Для image-сканов включена строгая fail-логика: `--exit-code 1`.  
  - Все JSON-отчёты сохраняются в `reports/trivy/` и загружаются как артефакты.  

- **Checkov + TFLint**  
  - Запускается полный анализ Terraform, Kubernetes и Ansible IaC.  
  - Отчёты сохраняются в `reports/checkov/`, `reports/tflint/` и `reports/ansible/`.  

- **OPA / Conftest**  
  - Политики Rego для Terraform, Kubernetes, Ansible и Infra_Compose вынесены отдельно.  
  - Есть unit-тесты политик (`security_test.rego`) и фикстуры valid/invalid.  

- **Kubeconform**  
  - Валидация Kubernetes-манифестов против CRD-схем Argo CD и Rollouts.  
  - Отчёты сохраняются в `reports/kubeconform/`.  

- **Supply chain verify (Cosign)**  
  - Образы подписываются через keyless OIDC.  
  - Верификация фиксирует, кем именно подписан артефакт.  
  - Сверяются `certificate-identity` и `oidc-issuer` — допускаются только образы, подписанные CI-процессом проекта.  

- **Backend / E2E (Python)**  
  - Линтеры Flake8, MyPy, Isort вынесены в отдельные джобы.  
  - Отчёты сохраняются в `reports/flake8/`, `reports/mypy/`, `reports/isort/`.  

- **Frontend (JS/TS)**  
  - Добавлен Prettier для код-стиля.  
  - Отчёты сохраняются в `reports/prettier/`.  

- **Ansible (Infra)**  
  - Включён ansible-lint для playbooks и ролей.  
  - DevSecOps-сканы через Semgrep и Checkov.  
  - Отчёты сохраняются в `reports/ansible-lint/`, `reports/semgrep/`, `reports/checkov/`.

- **Reports как артефакты**  
  - Добавлены артефакты:  
    - `semgrep-report`  
    - `checkov-report`  
    - `tflint-report`   
    - `polaris-report`  
    - `kubeconform-report`  
    - `dotenv-lint-report`  
    - `shellcheck-report`   
    - `helmfile-lint-report` 
    - `cosign-verify-report`  
    - `sbom-cyclonedx-backend.json`, `sbom-cyclonedx-frontend.json` (trivy генерирует sbom-отчеты - полный перечень библиотек и компонентов внутри образов)
    - `backend-flake8-report`  
    - `backend-mypy-report`  
    - `backend-isort-report`  
    - `e2e-flake8-report`  
    - `e2e-mypy-report`  
    - `e2e-isort-report`  
    - `frontend-prettier-report`  
    - `ansible-lint-report`
    - `opa-conftest-terraform-report`  
    - `opa-conftest-kubernetes-report`  
    - `opa-conftest-ansible-report`  
    - `opa-conftest-helm-report`  
    - `opa-conftest-infra-compose-report`  

### Итоговая версия

Полный пайплайн DevSecOps и GitOps практик для микросервисного проекта **health-api**.
Включает линтинг, DevSecOps-сканирование, сборку и подписание образов, покрывая все ключевые уровни инфраструктуры.

### Структура пайплайна

#### 1. Infra Compose

* **Dotenv Linter** — проверка переменных окружения  
* **YAML Lint** — единый стиль YAML  
* **Shellcheck** — анализ bash-скриптов  
* **DevSecOps (Gitleaks)** — поиск секретов  
* **DevSecOps (Conftest OPA)** — политики OPA  

#### 2. Terraform

* **TFLint** — анализ HCL  
* **DevSecOps (Checkov)** — IaC security scan  
* **DevSecOps (Conftest OPA)** — политики OPA  

#### 3. Helm

* **Dotenv Linter**  
* **YAML Lint**  
* **Shellcheck**  
* **Helm Lint**  
* **Helmfile Lint (safe)**  
* **Kubeconform** — валидация CRD  

**DevSecOps:**  
* Gitleaks (secrets)  
* Semgrep (статический анализ)  
* Trivy Config scan  
* Polaris (best practices)  
* Checkov (IaC security scan)  
* Conftest OPA (политики: values + rendered manifests)  

#### 4. Ansible

* **Ansible Lint** — анализ playbooks и ролей  

**DevSecOps:**  
* Semgrep (опасные паттерны)  
* Checkov (IaC security scan)  

#### 5. E2E Tests

* **Pre-commit** — базовые проверки  
* **Linter**  
* **Flake8** — PEP8  
* **MyPy** — типизация  
* **Isort** — порядок импортов  
* **DevSecOps (Semgrep + Trivy FS)** — статический анализ и поиск уязвимостей  

#### 6. Backend

* **Pre-commit**  
* **Linter**  
* **Flake8** — PEP8  
* **MyPy** — типизация  
* **Isort** — порядок импортов  
* **DevSecOps (Semgrep + Trivy FS)**  
* **DevSecOps image scan (Trivy)**  

#### 7. Frontend

* **Pre-commit**  
* **Linter**  
* **Prettier** — код-стиль  
* **DevSecOps (Semgrep + Trivy FS)**  
* **DevSecOps image scan (Trivy)**  

#### 8. Подпись образов

* **Cosign Sign Images (keyless OIDC)** — подписание stage-образов без ключей (через GitHub OIDC)

### Схема пайплайна

flowchart TD

    subgraph Linting
      A1[Infra Linting]
      A2[Helm Linting]
      A3[E2E Linting]
      A4[Backend Linting]
      A5[Frontend Linting]
      A6[Terraform Linting]
      A7[Ansible Linting]
    end

    subgraph DevSecOps
      B1[Infra DevSecOps]
      B2[Helm DevSecOps]
      B3[E2E DevSecOps]
      B4[Backend DevSecOps]
      B5[Frontend DevSecOps]
      B6[Terraform DevSecOps]
      B7[Ansible DevSecOps]
    end

    subgraph Build
      C1[Backend build & push (stage)]
      C2[Frontend build & push (stage)]
    end

    subgraph Tests
      D1[E2E tests on stage]
    end

    subgraph Security
      E1[Cosign Sign Images (OIDC)]
    end

    subgraph Deploy
      F1[ArgoCD Deploy to Stage/Prod]
    end

    %% Dependencies
    Linting --> DevSecOps --> Build --> Tests --> Security --> Deploy

### Стек инструментов

| Категория              | Инструмент                   | Назначение                                               |
|------------------------|------------------------------|---------------------------------------------------------|
| Supply chain security  | Cosign (OIDC)                | Подпись и верификация образов (keyless OIDC)            |
| Secrets & leaks        | Gitleaks                     | Поиск утечек и секретов                                 |
| SAST                   | Semgrep                      | Статический анализ Python/JS/IaC                        |
| SCA                    | Trivy FS/Image               | Анализ уязвимостей в зависимостях и образах             |
| Config Security        | Trivy Config                 | Анализ конфигураций IaC/K8s                             |
| IaC Security           | Checkov, TFLint              | Анализ Terraform, Ansible, K8s                          |
| Policy-as-Code         | OPA / Conftest               | Политики для Kubernetes, Terraform, Ansible             |
| K8s Best Practices     | Polaris                      | Проверка манифестов                                     |
| Schema Validation      | Kubeconform                  | Валидация CRD (ArgoCD, Rollouts)                        |
| Helm                   | Helm lint, Helmfile lint     | Проверка чартов и Helmfile                              |
| YAML style             | Yamllint                     | Единый стиль YAML                                       |
| Ansible                | ansible-lint, Checkov, Semgrep| Проверка ролей и DevSecOps-политики                     |
| Bash                   | Shellcheck                   | Анализ bash-скриптов                                    |
| Env files              | Dotenv-linter                | Валидация `.env`                                        |
| Compose configs        | docker-compose config        | Проверка docker-compose                                 |
| Code Quality           | Pre-commit                   | Хуки перед коммитом                                     |
| Backend/E2E Linters    | Flake8, MyPy, Isort, Black   | Форматирование, стиль и статическая типизация Python     |
| Frontend Linters       | ESLint, Prettier             | Стиль и форматирование JS/TS                            |

#### Линтеры и Code Quality

| Категория           | Инструмент               | Назначение                                    |
|---------------------|--------------------------|-----------------------------------------------|
| Helm                | Helm lint, Helmfile lint | Проверка чартов и Helmfile                    |
| YAML style          | Yamllint                 | Единый стиль YAML                             |
| Ansible             | ansible-lint             | Проверка ролей                                |
| Bash                | Shellcheck               | Анализ bash-скриптов                          |
| Env files           | Dotenv-linter            | Валидация `.env`                              |
| Compose configs     | docker-compose config    | Проверка docker-compose                       |
| Code Quality        | Pre-commit               | Хуки перед коммитом                           |
| Backend/E2E Linters | Flake8, MyPy, Isort, Black| Форматирование, стиль и типизация Python       |
| Frontend Linters    | ESLint, Prettier         | Стиль и форматирование JS/TS                  |

#### DevSecOps-инструменты

| Категория              | Инструмент        | Назначение                                               |
|------------------------|-------------------|---------------------------------------------------------|
| Supply chain security  | Cosign (OIDC)     | Подпись и верификация образов (keyless OIDC)            |
| Secrets & leaks        | Gitleaks          | Поиск утечек и секретов                                 |
| SAST                   | Semgrep           | Статический анализ Python/JS/IaC                        |
| SCA                    | Trivy FS/Image    | Анализ уязвимостей в зависимостях и образах             |
| Config Security        | Trivy Config      | Анализ конфигураций IaC/K8s                             |
| IaC Security           | Checkov, TFLint   | Анализ Terraform, Ansible, K8s                          |
| Policy-as-Code         | OPA / Conftest    | Политики для Kubernetes, Terraform, Ansible             |
| K8s Best Practices     | Polaris           | Проверка манифестов                                     |
| Schema Validation      | Kubeconform       | Валидация CRD (ArgoCD, Rollouts)                        |
| Ansible DevSecOps      | Semgrep, Checkov  | Анализ паттернов и IaC-политик                          |

---

# OWASP Top 10 и CWE 25 маппинг

## OWASP Top 10 

В данном разделе собран сводный маппинг реализованных практик безопасности по проекту **health-api**.  
Он отражает покрытие всех сервисов (Terraform/Terragrunt, Ansible, Helm/Argo Rollouts, K8s/Minikube) по категориям **OWASP Top 10**.

**A1 Broken Access Control**  
- Terraform/Terragrunt: воркеры без публичных IP, доступ к мастеру только по SSH  
- Ansible: закрытые воркеры, доступ через мастер; централизованный RBAC в Argo CD; GitHub SSO  
- Helm: управление rollout через Argo Rollouts; activeService исключает ручные переключения  
- K8s/Minikube: alias-service и единый nginx; минимизация ручных переключений  

**A2 Cryptographic Failures**  
- Terraform/Terragrunt: backend в Object Storage с SSE-KMS и versioning; секреты в .env вне Git  
- Ansible: секреты в Ansible Vault; bcrypt-хэш; .vault_pass.txt исключён  
- Helm: секреты не в values; gitleaks; опц. helm-secrets/sops  
- K8s/Minikube: аналогично Helm — секреты вне values; gitleaks; опц. helm-secrets/sops  

**A3 Injection**  
- Terraform/Terragrunt: исключение секретов из кода; tfvars/state вне Git; Gitleaks  
- Ansible: нет открытых секретов; ansible-lint, yamllint, shellcheck  
- Helm: нет hardcoded credentials; helm lint, trivy config, checkov  
- K8s/Minikube: helm lint, trivy config, checkov  

**A4 Insecure Design**  
- Terraform/Terragrunt: Conftest на plan (теги, KMS, запрет 0.0.0.0/0)  
- Ansible: разделение stage/prod; продовый профиль линтера; контроль sync-окон  
- Helm: Conftest-политики (запрет privileged, обязательные ресурсы, runAsNonRoot)  
- K8s/Minikube: Conftest (privileged запрещён, runAsNonRoot)  

**A5 Security Misconfiguration**  
- Terraform/Terragrunt: Checkov/TFLint — запрет небезопасных ресурсов  
- Ansible: deny-by-default порты; строгий RBAC; валидация конфигов  
- Helm: helm lint, kubeconform, checkov; deny-by-default ingress/сервисы  
- K8s/Minikube: helm lint, kubeconform, checkov; deny-by-default ingress/сервисы  

**A6 Vulnerable and Outdated Components**  
- Terraform/Terragrunt: TFLint/Checkov находят устаревшие ресурсы/провайдеры  
- Ansible: линт ролей, обновления пакетов  
- Helm: фиксированные версии чартов и образов; trivy-сканы  
- K8s/Minikube: фиксированные версии чартов/образов; trivy  

**A7 Identification and Authentication Failures**  
- Terraform/Terragrunt: доступ к state через Object Storage backend; секреты в Vault/.env  
- Ansible: GitHub SSO; роли по GitHub-группам; bcrypt; GHCR-токены в Vault  
- Helm: GHCR секреты хранятся безопасно; доступ через kubeconfig+RBAC  
- K8s/Minikube: GHCR секреты хранятся корректно; RBAC для helm-инфры минимальный (MVP)  

**A8 Software and Data Integrity Failures**  
- Terraform/Terragrunt: terraform validate/plan в CI; drift-detection; Conftest  
- Ansible: pre-commit хуки; централизованная сборка/доставка образов  
- Helm: helmfile diff; CI/CD пайплайн; cosign-подписи образов  
- K8s/Minikube: helmfile diff; CI/CD пайплайн; cosign при GHCR  

**A9 Security Logging and Monitoring Failures**  
- Terraform/Terragrunt: фиксация terragrunt plan в CI; drift-контроль  
- Ansible: observability (Jaeger) — в формате MVP; централизованное обсервабилити (Prometheus, VictoriaMetrics/Loki, Grafana, Jaeger, Alertmanager, экспортёры) в планах  
- Helm: observability (Jaeger) — базовый уровень; расширение до централизованного обсервабилити в планах  
- K8s/Minikube: observability (Jaeger) — в формате MVP; полный стек централизованного обсервабилити разворачивается локально в Docker Compose [prod-ready-dockerized-microservice-stack](https://github.com/Vikgur/prod-ready-dockerized-microservice-stack)  

**A10 SSRF**  
- Terraform/Terragrunt: только доверенные провайдеры; ограничение внешних data sources  
- Ansible: запрет небезопасных get_url; контроль источников  
- Helm: неприменимо напрямую; контроль через приложение и WAF  
- K8s/Minikube: аналогично Helm; контроль на уровне приложения/WAF  

## CWE Top 25 

В данном разделе собран маппинг реализованных практик безопасности по проекту **health-api** в разрезе **CWE Top 25**.  
Фокус на статический анализ кода (SAST), линтинг, сканирование зависимостей и policy-as-code.  

| CWE | Уязвимость | Инструменты / Практики |
|-----|------------|-------------------------|
| CWE-20 | Improper Input Validation | Semgrep (валидация входных данных), Flake8/Mypy (Python), ESLint/Prettier (JS/TS) |
| CWE-79 | Cross-Site Scripting (XSS) | Semgrep (XSS-правила), ESLint (frontend) |
| CWE-89 | SQL Injection | Semgrep (SQL-инъекции), Trivy FS (ORM/DB-драйверы) |
| CWE-78 | OS Command Injection | Semgrep (exec/commands), Shellcheck (bash-скрипты) |
| CWE-22 | Path Traversal | Semgrep (файловые операции), Flake8/Mypy (Python-файлы) |
| CWE-200 | Exposure of Sensitive Information | Gitleaks (секреты), dotenv-linter (.env), Trivy (утечки) |
| CWE-522 | Insufficiently Protected Credentials | Ansible Vault, Gitleaks, helm-secrets/sops |
| CWE-94 | Code Injection | Semgrep (eval/exec), ESLint (запрет eval) |
| CWE-787 / CWE-125 | Out-of-Bounds Write/Read | Trivy FS/Image (C/C++ библиотеки, Python пакеты) |
| CWE-416 | Use After Free | Trivy FS/Image (memory-bugs в зависимостях) |
| CWE-476 | NULL Pointer Dereference | Mypy (типизация Python), Semgrep (NoneType checks) |
| CWE-362 | Race Condition | Semgrep (параллельные операции), ansible-lint (идемпотентность) |
| CWE-732 | Incorrect Permission Assignment | Checkov/TFLint (IaC), Conftest (deny-by-default) |
| CWE-306 | Missing Authentication for Critical Function | Semgrep (endpoints), Ansible RBAC/SSO |
| CWE-798 | Hardcoded Credentials | Gitleaks (хардкоды), Checkov/Trivy (IaC) |
| CWE-611 | XML External Entity (XXE) | Semgrep (XXE), Trivy (XML-библиотеки) |
| CWE-918 | SSRF | Semgrep (requests/urllib/axios), Ansible (deny get_url) |
| CWE-352 | CSRF | Semgrep (CSRF), ESLint (API-вызовы) |
| CWE-863 | Incorrect Authorization | Ansible/Helm RBAC, Conftest (privileged deny) |
| CWE-269 | Privilege Management | Conftest (runAsRoot запрет), Polaris (securityContext) |
| CWE-400 | Resource Consumption (DoS) | Conftest (requests/limits), Polaris (quota/best practices) |
| Прочие CWE из Top 25 | Memory safety, logic flaws | Semgrep, Trivy, Checkov, комплексные правила |

## Аналитика и усиление проекта

Реализованный маппинг по **OWASP Top 10** и **CWE Top 25** покрывает все ключевые направления безопасности для DevSecOps-проекта **health-api**.  
Практики выстроены по уровню **best practice**, сбалансированно сочетают инфраструктурный контроль (IaC, RBAC, Secrets Management, подпись образов) и анализ кода (SAST, SCA, линтинг, policy-as-code).

### Возможные направления усиления

- **CSRF (CWE-352):** добавить поддержку CSRF-токенов в приложении. Сейчас избыточно для Swagger-доступа, но усиливает общий уровень безопасности.  
- **XSS (CWE-79):** включить Content Security Policy и secure headers на уровне Nginx/Helm. Для MVP можно считать опциональным, но в расширенной продовой версии это best practice.  
- **DoS (CWE-400):** базовая защита уже реализована в Nginx (ограничение запросов). Усилить можно rate limiting/circuit breaker на уровне ingress-контроллера.   
- **XXE (CWE-611):** использовать безопасные XML-парсеры (например, defusedxml для Python). В текущем API риск низкий, поэтому можно оставить как рекомендацию.  
- **SSRF (CWE-918):** подключить WAF/Ingress-регламенты. Для MVP это усложнит инфраструктуру без практической пользы, но в roadmap выглядит логично.  
- **Fuzzing:** точечный фаззинг эндпоинтов аутентификации и API с параметрами. Фаззинг всего API избыточен, так как набор эндпоинтов минимален.   

### Заключение

Проект выстроен **сбалансированно и по best practice**:  
- Покрытие OWASP и CWE через линтеры, сканеры и политики.  
- Безопасная цепочка поставки: подпись, верификация и drift-контроль.  
- Отсутствие перегруза инструментами — внедрено всё нужное, усиления оставлены как следующий уровень зрелости.  

Таким образом, проект демонстрирует **зрелый DevSecOps-подход**, где обязательные практики реализованы, а дополнительные отмечены как roadmap.
