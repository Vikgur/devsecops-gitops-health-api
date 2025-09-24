package infra_compose.security_test

import data.infra_compose.security

test_deny_latest {
  input := {"services": {"api": {"image": "latest"}}}
  security.deny[msg] with input as input
  msg == "Service api uses 'latest' tag. Pin version explicitly."
}

test_deny_no_healthcheck {
  input := {"services": {"db": {"image": "postgres:15"}}}
  security.deny[msg] with input as input
  msg == "Service db missing healthcheck"
}

test_deny_expose_0 {
  input := {"services": {"web": {"ports": ["0.0.0.0"]}}}
  security.deny[msg] with input as input
  msg == "Service web exposes port to 0.0.0.0"
}
