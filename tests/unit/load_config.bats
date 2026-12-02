#!/usr/bin/env bats

load '../helpers/setup'

setup() {
  if ! command -v yq >/dev/null 2>&1; then
    skip "yq not installed"
  fi
}

@test "project config applies level, timeout, template, and redact" {
  mkdir -p .ai-review
  cat > .ai-review/config.yaml <<'EOF'
version: 1
level: intenso
timeout_seconds: 42
template: pr-review
redact: true
EOF
  run ai_review --dry-run <<< "hello"
  [ "$status" -eq 0 ]
  [[ "$output" == *"service level: intense"* ]]
  [[ "$output" == *"- kimi:"* ]]
  [[ "$output" == *"timeout: 42s"* ]]
  [[ "$output" == *"template: pr-review"* ]]
  [[ "$output" == *"redact: yes"* ]]
}

@test "CLI -l overrides config level" {
  mkdir -p .ai-review
  cat > .ai-review/config.yaml <<'EOF'
version: 1
level: fast
EOF
  run ai_review --dry-run -l padrao -s "OK" <<< "hello"
  [ "$status" -eq 0 ]
  [[ "$output" == *"service level: standard"* ]]
  [[ "$output" == *"- codex:"* ]]
  [[ "$output" == *"- claude:"* ]]
  [[ "$output" == *"- agy:"* ]]
}

@test "YAML agents list and model overrides are accepted" {
  mkdir -p .ai-review
  cat > .ai-review/config.yaml <<'EOF'
version: 1
agents:
  - codex
  - kimi
models:
  codex: gpt-6.2-sol
effort:
  codex: medium
EOF
  run ai_review --dry-run -s "OK" <<< "hello"
  [ "$status" -eq 0 ]
  [[ "$output" == *"- codex: model=gpt-6.2-sol effort=medium"* ]]
  [[ "$output" == *"- kimi:"* ]]
  [[ "$output" != *"- claude:"* ]]
}
