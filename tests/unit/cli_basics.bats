#!/usr/bin/env bats

load '../helpers/setup'

@test "--help exits 0 and shows usage" {
  run ai_review --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage:"* ]]
  [[ "$output" == *"--level"* ]]
  [[ "$output" == *"--doctor"* ]]
}

@test "--version prints VERSION file" {
  run ai_review --version
  [ "$status" -eq 0 ]
  [[ "$output" == *"ai-review 0.3.0"* ]]
}

@test "--list-agents shows service levels and active agents" {
  run ai_review --list-agents
  [ "$status" -eq 0 ]
  [[ "$output" == *"standard"* ]]
  [[ "$output" == *"intense"* ]]
  [[ "$output" == *"codex"* ]]
  [[ "$output" == *"claude"* ]]
  [[ "$output" == *"agy"* ]]
  [[ "$output" == *"kimi"* ]]
  [[ "$output" == *"cursor"* ]]
}

@test "--doctor reports tools and agents" {
  run ai_review --doctor
  [ "$status" -eq 0 ]
  [[ "$output" == *"ai-review doctor"* ]]
  [[ "$output" == *"codex"* ]]
  [[ "$output" == *"agy"* ]]
  [[ "$output" == *"kimi"* ]]
}
