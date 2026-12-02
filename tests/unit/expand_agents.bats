#!/usr/bin/env bats

load '../helpers/setup'

@test "default / padrao level selects codex, claude, and agy at high effort" {
  run ai_review --dry-run -l padrao -s "OK" <<< "content"
  [ "$status" -eq 0 ]
  [[ "$output" == *"service level: standard"* ]]
  [[ "$output" == *"- codex: model=gpt-6.2-astra effort=high"* ]]
  [[ "$output" == *"- claude: model=claude-opus-5-5 effort=high"* ]]
  [[ "$output" == *"- agy: model=gemini-4-carbon-high"* ]]
  [[ "$output" != *"- kimi:"* ]]
}

@test "intenso level selects all 7 ecosystems at max/xhigh effort" {
  run ai_review --dry-run -l intenso -s "OK" <<< "content"
  [ "$status" -eq 0 ]
  [[ "$output" == *"service level: intense"* ]]
  [[ "$output" == *"- codex: model=gpt-6.2-astra effort=xhigh"* ]]
  [[ "$output" == *"- claude: model=claude-opus-5-5 effort=max"* ]]
  [[ "$output" == *"- agy:"* ]]
  [[ "$output" == *"- gemini:"* ]]
  [[ "$output" == *"- kimi:"* ]]
  [[ "$output" == *"- cursor:"* ]]
  [[ "$output" == *"- qwen:"* ]]
}

@test "preset fast selects agy with fast model" {
  run ai_review --dry-run -a fast -s "OK" <<< "content"
  [ "$status" -eq 0 ]
  [[ "$output" == *"service level: fast"* ]]
  [[ "$output" == *"- agy: model=gemini-4-hydrogen-medium"* ]]
  [[ "$output" != *"- codex:"* ]]
}

@test "-l intenso combined with explicit -a keeps explicit agents at intense effort" {
  run ai_review --dry-run -l intenso -a codex,antigravity -s "OK" <<< "content"
  [ "$status" -eq 0 ]
  [[ "$output" == *"service level: intense"* ]]
  [[ "$output" == *"- codex: model=gpt-6.2-astra effort=xhigh"* ]]
  [[ "$output" == *"- agy: model=gemini-4-carbon-high"* ]]
  [[ "$output" != *"- claude:"* ]]
}

@test "intenso soft-skips unauthenticated cursor while keeping remaining agents" {
  export MOCK_CURSOR_UNAUTH=1
  run ai_review --dry-run -l intenso -s "OK" <<< "content"
  [ "$status" -eq 0 ]
  [[ "$output" == *"not authenticated (skipped"* ]]
  [[ "$output" == *"- codex:"* ]]
  [[ "$output" == *"- kimi:"* ]]
  [[ "$output" != *"- cursor:"* ]]
}

@test "explicit -a cursor fails when cursor is unauthenticated" {
  export MOCK_CURSOR_UNAUTH=1
  run ai_review --dry-run -a cursor -s "OK" <<< "content"
  [ "$status" -eq 1 ]
  [[ "$output" == *"not authenticated"* ]]
}

@test "padrao substitutes gemini when agy is unauthenticated in subshell" {
  export MOCK_AGY_UNAUTH=1
  run ai_review --dry-run -l padrao -s "OK" <<< "content"
  [ "$status" -eq 0 ]
  [[ "$output" == *"substituting 'gemini'"* ]]
  [[ "$output" == *"- codex:"* ]]
  [[ "$output" == *"- claude:"* ]]
  [[ "$output" == *"- gemini:"* ]]
  [[ "$output" != *"- agy:"* ]]
}

@test "unknown agent or level fails with exit 2" {
  run ai_review --dry-run -a nope -s "OK" <<< "content"
  [ "$status" -eq 2 ]

  run ai_review --dry-run -l nope -s "OK" <<< "content"
  [ "$status" -eq 2 ]
}
