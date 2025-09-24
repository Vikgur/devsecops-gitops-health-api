package kubernetes.security

# Все контейнеры должны иметь resource requests/limits
deny[msg] {
  container := input.spec.containers[_]
  not container.resources.requests.cpu
  msg := sprintf("Container %s missing CPU request", [container.name])
}
deny[msg] {
  container := input.spec.containers[_]
  not container.resources.limits.cpu
  msg := sprintf("Container %s missing CPU limit", [container.name])
}
deny[msg] {
  container := input.spec.containers[_]
  not container.resources.requests.memory
  msg := sprintf("Container %s missing memory request", [container.name])
}
deny[msg] {
  container := input.spec.containers[_]
  not container.resources.limits.memory
  msg := sprintf("Container %s missing memory limit", [container.name])
}

# Запрещён образ с тегом :latest
deny[msg] {
  container := input.spec.containers[_]
  endswith(container.image, ":latest")
  msg := sprintf("Container %s uses latest tag", [container.name])
}

# Должен быть задан securityContext.runAsNonRoot
deny[msg] {
  container := input.spec.containers[_]
  not container.securityContext.runAsNonRoot
  msg := sprintf("Container %s must runAsNonRoot", [container.name])
}
