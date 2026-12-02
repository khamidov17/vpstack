# shellcheck shell=bash disable=SC2034
# Shared setup for the vpstack bats suite.
#
# Every test runs in a throwaway HOME and working directory so nothing touches
# the developer's real ~/.vpstack state. No GPU, datasets or network required.

REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
BIN="$REPO_ROOT/bin"

setup_isolated_env() {
  export HOME="$BATS_TEST_TMPDIR/home"
  mkdir -p "$HOME" "$BATS_TEST_TMPDIR/work"
  cd "$BATS_TEST_TMPDIR/work" || return 1
  unset USER_OVERRIDE
}

# Put a fake `curl` first on PATH that records every invocation, so tests can
# assert whether a script attempted a network call.
install_curl_spy() {
  mkdir -p "$BATS_TEST_TMPDIR/spy"
  cat > "$BATS_TEST_TMPDIR/spy/curl" <<'SPY'
#!/usr/bin/env bash
echo "$*" >> "$CURL_SPY_LOG"
printf '%s' "${CURL_SPY_BODY:-}"
exit 0
SPY
  chmod +x "$BATS_TEST_TMPDIR/spy/curl"
  export CURL_SPY_LOG="$BATS_TEST_TMPDIR/curl-calls.log"
  : > "$CURL_SPY_LOG"
  export PATH="$BATS_TEST_TMPDIR/spy:$PATH"
}
