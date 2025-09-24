package infra_compose.security

# Запрещаем image: latest
deny[msg] {
  input.services[service].image == "latest"
  msg := sprintf("Service %s uses 'latest' tag. Pin version explicitly.", [service])
}

# Каждый сервис обязан иметь healthcheck
deny[msg] {
  not input.services[service].healthcheck
  msg := sprintf("Service %s missing healthcheck", [service])
}

# Запрещаем маппинг портов на 0.0.0.0
deny[msg] {
  some port
  input.services[service].ports[port] == "0.0.0.0"
  msg := sprintf("Service %s exposes port to 0.0.0.0", [service])
}
