#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

PASS=0
FAIL=0

assert_eq() {
  local expected="$1" actual="$2" label="$3"
  if [[ "$expected" == "$actual" ]]; then
    PASS=$(( PASS + 1 ))
    printf 'PASS: %s\n' "$label"
  else
    FAIL=$(( FAIL + 1 ))
    printf 'FAIL: %s (expected=%q actual=%q)\n' "$label" "$expected" "$actual" >&2
  fi
}

assert_contains() {
  local haystack="$1" needle="$2" label="$3"
  if [[ "$haystack" == *"$needle"* ]]; then
    PASS=$(( PASS + 1 ))
    printf 'PASS: %s\n' "$label"
  else
    FAIL=$(( FAIL + 1 ))
    printf 'FAIL: %s (missing %q in %q)\n' "$label" "$needle" "$haystack" >&2
  fi
}

# 0. basics_walkthrough.sh & script_template.sh
bw_out="$(bash "$ROOT_DIR/00_linux_commands_basics/basics_walkthrough.sh")"
assert_contains "$bw_out" "summary servers=4 ok=3 warn=1 failed=0" "basics_walkthrough loops, functions, and case on demo_data"
tmpl_out="$(bash "$ROOT_DIR/00_linux_commands_basics/script_template.sh" --env prod --dry-run)"
assert_contains "$tmpl_out" "env=prod dry_run=1" "script_template parses args and logs cleanly"

# 1. vars_quoting_arrays.sh
vars_out="$(bash "$ROOT_DIR/01_shell_basics_and_quoting/vars_quoting_arrays.sh" --env prod --prefix /srv/logs/)"
assert_contains "$vars_out" "env=prod retention_days=30 log_root=/srv/logs service_count=3" "vars_quoting_arrays associative lookup & normalization"
assert_contains "$vars_out" "service=auth api slug=auth-api" "vars_quoting_arrays handles spaces in array elements"

# 2. getopts_template.sh
g_out="$(bash "$ROOT_DIR/01_shell_basics_and_quoting/getopts_template.sh" -n nightly_etl -r 5 -d arg1)"
assert_eq "job=nightly_etl retries=5 dry_run=1 extra_args=1" "$g_out" "getopts_template parses flags and positional count"

set +e
bash "$ROOT_DIR/01_shell_basics_and_quoting/getopts_template.sh" -n "bad name" 2>/dev/null
bad_rc=$?
set -e
assert_eq "2" "$bad_rc" "getopts_template rejects invalid job name"

# 3. acl_umask_lab.sh
mkdir -p "$TMP_DIR/scan_dir"
printf 'a' > "$TMP_DIR/scan_dir/file one.txt"
printf 'b' > "$TMP_DIR/scan_dir/file_two.txt"
acl_out="$(bash "$ROOT_DIR/02_users_permissions_and_files/acl_umask_lab.sh" --mode 0750 --umask 0027 --scan "$TMP_DIR/scan_dir")"
assert_contains "$acl_out" "mode=0750 symbolic=rwxr-x--- umask=0027 default_file=640 default_dir=750" "acl_umask_lab decodes permissions and umask"
assert_contains "$acl_out" "total_files=2" "acl_umask_lab scans filenames with spaces safely"

# 4. rotate_logs.sh
log_file="$TMP_DIR/app.log"
printf '12345' > "$log_file"
skip_out="$(bash "$ROOT_DIR/03_pipelines_and_log_rotation/rotate_logs.sh" --file "$log_file" --max-bytes 100)"
assert_contains "$skip_out" "skip=under_threshold" "rotate_logs skips files below threshold"

touch "$TMP_DIR/app.log.20220101T000000Z.gz" "$TMP_DIR/app.log.20220102T000000Z.gz"
printf '0123456789abcdef' > "$log_file"
rot_out="$(bash "$ROOT_DIR/03_pipelines_and_log_rotation/rotate_logs.sh" --file "$log_file" --max-bytes 10 --keep 2)"
assert_contains "$rot_out" "rotated=" "rotate_logs compresses oversized log"
assert_eq "0" "$(wc -c < "$log_file" | tr -d ' ')" "rotate_logs truncates active log"
gz_count="$(find "$TMP_DIR" -maxdepth 1 -type f -name 'app.log.*.gz' | wc -l | tr -d ' ')"
assert_eq "2" "$gz_count" "rotate_logs prunes older archives to --keep 2"

# 5. env_template_render.sh
cat > "$TMP_DIR/app.conf.tmpl" <<'EOF'
host={{APP_HOST}}
port={{APP_PORT}}
EOF
rendered_out="$(APP_HOST=127.0.0.1 APP_PORT=8080 bash "$ROOT_DIR/03_pipelines_and_log_rotation/env_template_render.sh" --template "$TMP_DIR/app.conf.tmpl")"
assert_contains "$rendered_out" "host=127.0.0.1" "env_template_render substitutes APP_HOST"
assert_contains "$rendered_out" "port=8080" "env_template_render substitutes APP_PORT"

set +e
APP_HOST=localhost bash "$ROOT_DIR/03_pipelines_and_log_rotation/env_template_render.sh" --template "$TMP_DIR/app.conf.tmpl" 2>/dev/null
miss_rc=$?
set -e
assert_eq "3" "$miss_rc" "env_template_render fails with code 3 on missing env var"

# 6. health_watchdog.sh
marker="$TMP_DIR/ready.pid"
printf '1234\n' > "$marker"
wd_ok="$(bash "$ROOT_DIR/04_systemd_cron_and_watchdogs/health_watchdog.sh" --path "$TMP_DIR" --disk-max 101 --require-file "$marker")"
assert_contains "$wd_ok" '"status":"healthy"' "health_watchdog reports healthy when marker exists"

set +e
wd_fail="$(bash "$ROOT_DIR/04_systemd_cron_and_watchdogs/health_watchdog.sh" --path "$TMP_DIR" --disk-max 101 --require-file "$TMP_DIR/nope.pid")"
wd_rc=$?
set -e
assert_eq "1" "$wd_rc" "health_watchdog exits 1 when required file is missing"
assert_contains "$wd_fail" '"status":"unhealthy"' "health_watchdog reports unhealthy JSON"

printf '\nSummary: %d passed, %d failed\n' "$PASS" "$FAIL"
(( FAIL == 0 ))
