#!/usr/bin/env bash
set -euo pipefail

# Runnable walkthrough of Bash strict mode, redirection, pipes, process exit codes, and traps.
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

cat <<'EOF' > "$work_dir/events.txt"
2024-01-01 INFO boot
2024-01-01 WARN high_mem
2024-01-02 ERROR disk_full
2024-01-02 INFO recovered
EOF

total="$(wc -l < "$work_dir/events.txt" | tr -d ' ')"
warnings="$(grep -c 'WARN' "$work_dir/events.txt" || true)"
errors="$(grep -c 'ERROR' "$work_dir/events.txt" || true)"
last_ts="$(tail -n 1 "$work_dir/events.txt" | awk '{print $1}')"

printf 'total=%s warnings=%s errors=%s last_date=%s\n' \
  "$total" "$warnings" "$errors" "$last_ts"
