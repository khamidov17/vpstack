#!/usr/bin/env bats
load test_helper

setup() { setup_isolated_env; }

@test "detect: empty directory is NO_MATCH" {
  run "$BIN/vpstack-detect" --no-cache
  [ "$status" -eq 0 ]
  [ "${lines[0]}" = "NO_MATCH" ]
}

@test "detect: .vpstack/enabled marker forces activation" {
  mkdir .vpstack && touch .vpstack/enabled
  run "$BIN/vpstack-detect" --no-cache
  [ "${lines[0]}" = "ENABLED_EXPLICIT" ]
}

@test "detect: .vpstack/disabled marker wins and stays silent" {
  mkdir .vpstack && touch .vpstack/disabled
  echo "voice-anonymization VP2026 speechbrain" > README.md
  run "$BIN/vpstack-detect" --no-cache
  [ "${lines[0]}" != "ENABLED_EXPLICIT" ]
  [ "${lines[0]}" != "DETECTED_FIRST_RUN" ]
}

@test "detect: voice-anonymization keywords in README are detected" {
  echo "Our VP2026 voice-anonymization system" > README.md
  run "$BIN/vpstack-detect" --no-cache
  [ "${lines[0]}" != "NO_MATCH" ]
}

@test "slug: is basename plus 8 hex chars and is stable" {
  run "$BIN/vpstack-slug"
  [ "$status" -eq 0 ]
  [[ "$output" =~ ^work-[0-9a-f]{8}$ ]]
  first="$output"
  run "$BIN/vpstack-slug"
  [ "$output" = "$first" ]
}

@test "slug: differs between users on the same path" {
  a=$(USER=alice "$BIN/vpstack-slug")
  b=$(USER=bob "$BIN/vpstack-slug")
  [ "$a" != "$b" ]
}

@test "skill-init: prints key=value activation lines" {
  run "$BIN/vpstack-skill-init"
  [ "$status" -eq 0 ]
  [[ "$output" == *"ACTIVATION="* ]]
  [[ "$output" == *"SESSION_ID="* ]]
}
