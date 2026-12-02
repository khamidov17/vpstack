#!/usr/bin/env bats
load test_helper

setup() { setup_isolated_env; }

@test "lock: with no arguments prints usage" {
  run "$BIN/vpstack-lock"
  [[ "$output" == *"Usage"* ]]
}

@test "lock: generate writes a lock file with a sha256 entry" {
  echo "weights" > model.bin
  run "$BIN/vpstack-lock" generate model.bin
  [ "$status" -eq 0 ]
  grep -qE '^model +sha256:[0-9a-f]{64} +model.bin' checkpoints.lock
}

@test "lock: verify passes on unchanged files" {
  echo "weights" > model.bin
  "$BIN/vpstack-lock" generate model.bin
  run "$BIN/vpstack-lock" verify checkpoints.lock
  [ "$status" -eq 0 ]
  [[ "$output" == *"1/1 OK"* ]]
}

@test "lock: verify fails when a file changes" {
  echo "weights" > model.bin
  "$BIN/vpstack-lock" generate model.bin
  echo "tampered" >> model.bin
  run "$BIN/vpstack-lock" verify checkpoints.lock
  [ "$status" -eq 1 ]
  [[ "$output" == *"MISMATCH"* ]]
}

@test "lock: verify on a missing lock file errors" {
  run "$BIN/vpstack-lock" verify nope.lock
  [ "$status" -ne 0 ]
  [[ "$output" == *"not found"* ]]
}
