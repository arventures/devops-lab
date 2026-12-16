#!/usr/bin/env bats
# Tests for scripts/log-summary.sh. Run them with: bats test/

setup() {
  SCRIPT="$BATS_TEST_DIRNAME/../scripts/log-summary.sh"
  LOG="$BATS_TEST_TMPDIR/access.log"
  cat > "$LOG" <<'LOG'
10.0.0.1 - - [15/Dec/2026:10:00:01 +0000] "GET / HTTP/1.1" 200 512
10.0.0.2 - - [15/Dec/2026:10:00:02 +0000] "GET /login HTTP/1.1" 200 128
10.0.0.1 - - [15/Dec/2026:10:00:03 +0000] "POST /login HTTP/1.1" 500 64
10.0.0.3 - - [15/Dec/2026:10:00:04 +0000] "GET /missing HTTP/1.1" 404 32
10.0.0.2 - - [15/Dec/2026:10:00:05 +0000] "GET / HTTP/1.1" 200 512
10.0.0.1 - - [15/Dec/2026:10:00:06 +0000] "POST /login HTTP/1.1" 503 64
LOG
}

@test "counts every request" {
  run "$SCRIPT" "$LOG"
  [ "$status" -eq 0 ]
  [ "${lines[0]}" = "Requests: 6" ]
}

@test "counts server errors (5xx)" {
  run "$SCRIPT" "$LOG"
  [ "${lines[1]}" = "Server errors: 2" ]
}

@test "lists status codes, most common first" {
  run "$SCRIPT" "$LOG"
  [ "${lines[2]}" = "200 3" ]
  [ "${lines[3]}" = "404 1" ]
  [ "${lines[4]}" = "500 1" ]
  [ "${lines[5]}" = "503 1" ]
  [ "${#lines[@]}" -eq 6 ]
}

@test "an empty log has no requests" {
  : > "$LOG"
  run "$SCRIPT" "$LOG"
  [ "$status" -eq 0 ]
  [ "$output" = "$(printf 'Requests: 0\nServer errors: 0')" ]
}

@test "a missing file is an error" {
  run "$SCRIPT" /no/such/file.log
  [ "$status" -eq 1 ]
  [[ "$output" == *"no such file"* ]]
}

@test "no file given prints how to use it" {
  run "$SCRIPT"
  [ "$status" -eq 2 ]
  [[ "$output" == *"Usage"* ]]
}
