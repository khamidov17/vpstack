#!/usr/bin/env bats
# Learnings, timeline and the experiment store (vpbrain), all file-based.
load test_helper

setup() { setup_isolated_env; }

@test "learnings: JSON form is stored and searchable" {
  run "$BIN/vpstack-learnings-log" '{"key":"b1-short","insight":"short clips leak","source":"test","confidence":0.9}'
  [ "$status" -eq 0 ]
  run "$BIN/vpstack-learnings-search" short
  [ "$status" -eq 0 ]
  [[ "$output" == *"short clips leak"* ]]
}

@test "learnings: flag form is stored" {
  "$BIN/vpstack-learnings-log" --key k1 --insight "flag insight" --source test
  run "$BIN/vpstack-learnings-search" flag
  [[ "$output" == *"flag insight"* ]]
}

@test "learnings: search with nothing logged says so" {
  run "$BIN/vpstack-learnings-search"
  [[ "$output" == *"No learnings yet"* ]]
}

@test "timeline: usage message without arguments" {
  run "$BIN/vpstack-timeline-log"
  [[ "$output" == *"Usage"* ]]
}

@test "timeline: event is appended to the analytics log" {
  "$BIN/vpstack-timeline-log" '{"skill":"vp-eval","event":"started"}'
  grep -q "vp-eval" "$HOME/.vpstack/analytics/timeline.jsonl"
}

@test "brain: list on an empty store" {
  run "$BIN/vpstack-brain" list
  [ "$status" -eq 0 ]
  [[ "$output" == *"No experiments yet"* ]]
}

@test "brain: unknown subcommand is rejected" {
  run "$BIN/vpstack-brain" bogus
  [ "$status" -ne 0 ]
  [[ "$output" == *"Unknown subcommand"* ]]
}

@test "brain: projects lists the active project" {
  "$BIN/vpstack-learnings-log" --key k --insight i
  run "$BIN/vpstack-brain" projects
  [ "$status" -eq 0 ]
  [[ "$output" == *"work-"* ]]
}
