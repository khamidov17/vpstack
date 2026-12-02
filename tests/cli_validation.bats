#!/usr/bin/env bats
# Argument parsing and input validation for the ML-facing tools. These tests
# only exercise the failure paths that fire before any model or dataset is
# needed, so they run anywhere.
load test_helper

setup() { setup_isolated_env; }

@test "every bash tool answers --help with exit 0 and a usage header" {
  for tool in b1 b2 brain config deps detect eval lock score telemetry-log update-check upgrade utmos wer; do
    run "$BIN/vpstack-$tool" --help
    [ "$status" -eq 0 ] || { echo "vpstack-$tool --help exited $status"; return 1; }
    [[ "$output" == *"vpstack"* ]] || { echo "vpstack-$tool --help had no header"; return 1; }
  done
}

@test "b1: requires --data_path" {
  run "$BIN/vpstack-b1"
  [ "$status" -ne 0 ]
  [[ "$output" == *"--data_path required"* ]]
}

@test "b1: rejects a nonexistent data path" {
  run "$BIN/vpstack-b1" --data_path /nonexistent/vpstack-test
  [ "$status" -ne 0 ]
  [[ "$output" == *"does not exist"* ]]
}

@test "b1: rejects unknown flags" {
  run "$BIN/vpstack-b1" --bogus
  [ "$status" -ne 0 ]
  [[ "$output" == *"Unknown flag"* ]]
}

@test "b2: requires --output_dir" {
  run "$BIN/vpstack-b2" --data_path .
  [ "$status" -ne 0 ]
  [[ "$output" == *"--output_dir required"* ]]
}

@test "b2: rejects an unknown backend" {
  run "$BIN/vpstack-b2" --data_path . --output_dir out --backend bogus
  [ "$status" -ne 0 ]
  [[ "$output" == *"external|pool-selection|speechbrain-vc"* ]]
}

@test "score: requires --anonymized_path" {
  run "$BIN/vpstack-score"
  [ "$status" -ne 0 ]
  [[ "$output" == *"--anonymized_path required"* ]]
}

@test "score: requires --trial_list" {
  run "$BIN/vpstack-score" --anonymized_path .
  [ "$status" -ne 0 ]
  [[ "$output" == *"--trial_list required"* ]]
}

@test "wer: requires --hypothesis_path" {
  run "$BIN/vpstack-wer"
  [ "$status" -ne 0 ]
  [[ "$output" == *"--hypothesis_path required"* ]]
}

@test "wer: rejects a missing reference file" {
  run "$BIN/vpstack-wer" --hypothesis_path . --reference_text missing.tsv
  [ "$status" -ne 0 ]
  [[ "$output" == *"does not exist"* ]]
}

@test "utmos: requires --audio_path" {
  run "$BIN/vpstack-utmos"
  [ "$status" -ne 0 ]
  [[ "$output" == *"--audio_path required"* ]]
}

@test "eval: requires --anonymized_path" {
  run "$BIN/vpstack-eval"
  [ "$status" -ne 0 ]
  [[ "$output" == *"--anonymized_path required"* ]]
}

@test "deps: packages maps a feature to its pip requirements" {
  run "$BIN/vpstack-deps" packages b1
  [ "$status" -eq 0 ]
  [ "$output" = "numpy scipy soundfile" ]
}

@test "deps: rejects an unknown feature" {
  run "$BIN/vpstack-deps" check bogus
  [ "$status" -ne 0 ]
  [[ "$output" == *"Unknown feature"* ]]
}

@test "deps: list names every feature" {
  run "$BIN/vpstack-deps" list
  [ "$status" -eq 0 ]
  for f in b1 score wer utmos b2-pool b2-sbvc; do [[ "$output" == *"$f"* ]]; done
}
