#!/usr/bin/env bats

load '../helpers/setup'

@test "fan-out across standard agents and kimi stream-json succeeds" {
  run ai_review -a codex,claude,agy,kimi,cursor -s "OK" --timeout 30 <<< "review me"
  [ "$status" -eq 0 ]
  [[ "$output" == *"mock codex review OK"* ]]
  [[ "$output" == *"mock claude review OK"* ]]
  [[ "$output" == *"mock agy review OK"* ]]
  [[ "$output" == *"mock kimi review OK"* ]]
  [[ "$output" == *"mock cursor review OK"* ]]
  [[ "$output" == *"ok=5"* ]]
}

@test "output file is written" {
  out="${BATS_TEST_TMPDIR}/report.md"
  run ai_review -a agy -s "OK" -o "$out" <<< "review me"
  [ "$status" -eq 0 ]
  [ -f "$out" ]
  grep -q "mock agy review OK" "$out"
}

@test "timeout yields status 124 for slow agent" {
  export MOCK_QWEN_SLEEP=5
  run ai_review -a qwen -s "OK" --timeout 1 <<< "slow"
  [ "$status" -eq 0 ]
  [[ "$output" == *"timeout=1"* ]] || [[ "$output" == *"status=124"* ]]
}
