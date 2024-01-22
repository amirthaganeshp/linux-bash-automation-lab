#!/usr/bin/env bash
set -euo pipefail

# Demonstrates Bash script anatomy: functions with local vars, for/while loops,
# if/elif/else, case branching, and reading dummy files in demo_data/.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEMO_DIR="$SCRIPT_DIR/demo_data"
WORK_DIR=""

cleanup() {
  if [[ -n "$WORK_DIR" && -d "$WORK_DIR" ]]; then
    rm -rf "$WORK_DIR"
  fi
}
trap cleanup EXIT

classify_job() {
  local exit_code="$1"
  if (( exit_code == 0 )); then
    printf 'ok'
  elif (( exit_code == 2 )); then
    printf 'warning'
  else
    printf 'failed'
  fi
}

main() {
  WORK_DIR="$(mktemp -d)"

  # 1. while-read loop over demo_data/servers.txt
  local server_count=0
  while IFS=' ' read -r host role; do
    [[ -z "$host" ]] && continue
    server_count=$(( server_count + 1 ))
    printf 'server=%s role=%s\n' "$host" "$role"
  done < "$DEMO_DIR/servers.txt"

  # 2. for-loop over an indexed array
  local stages=("extract" "transform" "load")
  local step_num=0
  for stage in "${stages[@]}"; do
    step_num=$(( step_num + 1 ))
    printf 'stage_%d=%s\n' "$step_num" "$stage"
  done

  # 3. while-read CSV + function call + case statement
  local ok_count=0 warn_count=0 fail_count=0
  while IFS=',' read -r job_name env_name exit_code; do
    [[ "$job_name" == "job_name" ]] && continue
    local status
    status="$(classify_job "$exit_code")"
    case "$status" in
      ok)      ok_count=$(( ok_count + 1 )) ;;
      warning) warn_count=$(( warn_count + 1 )) ;;
      failed)  fail_count=$(( fail_count + 1 )) ;;
    esac
    printf 'job=%s env=%s status=%s\n' "$job_name" "$env_name" "$status"
  done < "$DEMO_DIR/jobs.csv"

  printf 'summary servers=%d ok=%d warn=%d failed=%d\n' \
    "$server_count" "$ok_count" "$warn_count" "$fail_count"
}

main "$@"
