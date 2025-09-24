plugin "aws" {
  enabled = true
  version = "0.31.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}

plugin "terraform" {
  enabled = true
  version = "0.5.0"
  source  = "github.com/terraform-linters/tflint-ruleset-terraform"
}

# Общие настройки
config {
  call_module_type = "all"
  force            = false
  module           = true
  deep_check       = true
}

# Игнорируем dev и вендорные директории
ignore_module = [
  "terraform/.terraform",
  "terraform/tests/*",
  "charts/bitnami_charts/*"
]

rule "terraform_unused_declarations" {
  enabled = true
}

rule "terraform_deprecated_interpolation" {
  enabled = true
}

rule "terraform_comment_syntax" {
  enabled = true
}
