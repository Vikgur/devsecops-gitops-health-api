package kubernetes.security_test

import data.kubernetes.security

test_deny_missing_requests {
  input := {"spec": {"containers": [{"name": "app", "resources": {"limits": {"cpu": "500m"}}}]}}
  security.deny[msg] with input as input
  msg == "Container app missing CPU request"
}

test_deny_latest_tag {
  input := {"spec": {"containers": [{"name": "app", "image": "nginx:latest", "resources": {"requests": {"cpu": "100m", "memory": "128Mi"}, "limits": {"cpu": "500m", "memory": "256Mi"}}}]}}
  security.deny[msg] with input as input
  msg == "Container app uses latest tag"
}

test_deny_run_as_root {
  input := {"spec": {"containers": [{"name": "app", "image": "nginx:1.21", "resources": {"requests": {"cpu": "100m", "memory": "128Mi"}, "limits": {"cpu": "500m", "memory": "256Mi"}}}]}}
  security.deny[msg] with input as input
  msg == "Container app must runAsNonRoot"
}
