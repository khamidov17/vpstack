#!/usr/bin/env bats
load test_helper

setup() { setup_isolated_env; }

@test "config: get on an unset key prints an empty line" {
  run "$BIN/vpstack-config" get telemetry
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "config: set then get round-trips" {
  "$BIN/vpstack-config" set telemetry off
  run "$BIN/vpstack-config" get telemetry
  [ "$status" -eq 0 ]
  [ "$output" = "off" ]
}

@test "config: rejects an invalid telemetry mode" {
  run "$BIN/vpstack-config" set telemetry bogus
  [ "$status" -ne 0 ]
  [[ "$output" == *"off|anonymous|community"* ]]
}

@test "config: list shows stored keys and unset removes them" {
  "$BIN/vpstack-config" set telemetry anonymous
  run "$BIN/vpstack-config" list
  [[ "$output" == *"telemetry=anonymous"* ]]
  "$BIN/vpstack-config" unset telemetry
  run "$BIN/vpstack-config" get telemetry
  [ -z "$output" ]
}

@test "config: corrupt config.json is reported, not silently ignored" {
  mkdir -p "$HOME/.vpstack"
  echo '{not json' > "$HOME/.vpstack/config.json"
  run "$BIN/vpstack-config" get telemetry
  [[ "$output" == *"invalid JSON"* ]]
}
