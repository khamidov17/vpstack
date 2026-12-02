#!/usr/bin/env bats
load test_helper

setup() { setup_isolated_env; install_curl_spy; }

@test "telemetry: default mode is off and makes no network call" {
  run "$BIN/vpstack-telemetry-log" --skill vp-eval --outcome success --duration 3
  [ "$status" -eq 0 ]
  [ ! -s "$CURL_SPY_LOG" ]
}

@test "telemetry: community mode without an endpoint still makes no network call" {
  "$BIN/vpstack-config" set telemetry community
  run "$BIN/vpstack-telemetry-log" --skill vp-eval --outcome success --duration 3
  [ "$status" -eq 0 ]
  sleep 0.2
  [ ! -s "$CURL_SPY_LOG" ]
}

@test "telemetry: configured endpoint is used for the POST" {
  "$BIN/vpstack-config" set telemetry anonymous
  "$BIN/vpstack-config" set telemetry_endpoint https://collector.invalid/v1/event
  run "$BIN/vpstack-telemetry-log" --skill vp-eval --outcome success
  [ "$status" -eq 0 ]
  sleep 0.5
  grep -q "collector.invalid" "$CURL_SPY_LOG"
}

@test "telemetry: anonymous payload has no device id or timestamp" {
  "$BIN/vpstack-config" set telemetry anonymous
  run "$BIN/vpstack-telemetry-log" --skill vp-eval --outcome success --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *'"skill": "vp-eval"'* ]]
  [[ "$output" != *device_id* ]]
  [[ "$output" != *'"ts"'* ]]
}

@test "telemetry: community payload only contains allowlisted keys" {
  "$BIN/vpstack-config" set telemetry community
  run "$BIN/vpstack-telemetry-log" --skill vp-eval --outcome success --duration 3 --dry-run
  [ "$status" -eq 0 ]
  python3 - "$output" <<'PY'
import json, sys
allowed = {"skill", "outcome", "vpstack_version", "ts", "duration_s", "device_id", "error_class"}
assert set(json.loads(sys.argv[1])) <= allowed
PY
}

@test "telemetry: skill names outside the vp- allowlist are dropped" {
  "$BIN/vpstack-config" set telemetry community
  run "$BIN/vpstack-telemetry-log" --skill "evil; rm -rf" --outcome success --dry-run
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "update-check: reports UPGRADE_AVAILABLE when the endpoint is newer" {
  export CURL_SPY_BODY="99.0.0"
  "$BIN/vpstack-config" set version_endpoint https://versions.invalid/VERSION
  run "$BIN/vpstack-update-check" --no-cache
  [ "$status" -eq 0 ]
  [[ "$output" == "UPGRADE_AVAILABLE "*" 99.0.0" ]]
}

@test "update-check: silent when up to date" {
  CURL_SPY_BODY="$(cat "$REPO_ROOT/VERSION")"; export CURL_SPY_BODY
  "$BIN/vpstack-config" set version_endpoint https://versions.invalid/VERSION
  run "$BIN/vpstack-update-check" --no-cache
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "update-check: honors version_check=false" {
  "$BIN/vpstack-config" set version_check false
  run "$BIN/vpstack-update-check" --no-cache
  [ "$status" -eq 0 ]
  [ ! -s "$CURL_SPY_LOG" ]
}

@test "update-check: ignores a malformed version from the endpoint" {
  export CURL_SPY_BODY="<html>oops</html>"
  "$BIN/vpstack-config" set version_endpoint https://versions.invalid/VERSION
  run "$BIN/vpstack-update-check" --no-cache
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "upgrade: --check prints the installed version without touching anything" {
  run "$BIN/vpstack-upgrade" --check
  [ "$status" -eq 0 ]
  [[ "$output" == "Installed: $(tr -d '[:space:]' < "$REPO_ROOT/VERSION")" ]]
}

@test "upgrade: rejects unknown flags" {
  run "$BIN/vpstack-upgrade" --bogus
  [ "$status" -ne 0 ]
}

@test "metadata: VERSION matches package.json" {
  v=$(tr -d '[:space:]' < "$REPO_ROOT/VERSION")
  p=$(node -p "require('$REPO_ROOT/package.json').version")
  [ "$v" = "$p" ]
}

@test "skills: every SKILL.md has name and description frontmatter" {
  for f in "$REPO_ROOT"/skills/*/SKILL.md; do
    [ "$(head -1 "$f")" = "---" ] || { echo "$f: no frontmatter"; return 1; }
    grep -q '^name: ' "$f" || { echo "$f: no name"; return 1; }
    grep -q '^description:' "$f" || { echo "$f: no description"; return 1; }
  done
}
