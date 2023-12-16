#!/usr/bin/env bash
set -euo pipefail

# Watchdog script intended for systemd timer or cron execution.
# Checks disk usage and required marker/PID files, emitting single-line JSON status.
usage() {
  cat <<'EOF'
Usage: health_watchdog.sh [--path <dir>] [--disk-max <pct>] [--require-file <path>]...
EOF
}

CHECK_PATH="."
DISK_MAX=90
REQUIRED_FILES=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --path)
      CHECK_PATH="$2"
      shift 2
      ;;
    --disk-max)
      DISK_MAX="$2"
      shift 2
      ;;
    --require-file)
      REQUIRED_FILES+=("$2")
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown argument: %s\n' "$1" >&2
      exit 2
      ;;
  esac
done

disk_pct="$(df -P "$CHECK_PATH" | awk 'NR==2 {gsub(/%/, "", $5); print $5}')"
missing_count=0
if (( ${#REQUIRED_FILES[@]} > 0 )); then
  for req in "${REQUIRED_FILES[@]}"; do
    if [[ ! -f "$req" ]]; then
      missing_count=$(( missing_count + 1 ))
    fi
  done
fi

status="healthy"
exit_code=0
if (( disk_pct >= DISK_MAX || missing_count > 0 )); then
  status="unhealthy"
  exit_code=1
fi

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf '{"timestamp":"%s","status":"%s","disk_used_pct":%s,"disk_max_pct":%s,"missing_files":%d}\n' \
  "$ts" "$status" "$disk_pct" "$DISK_MAX" "$missing_count"
exit "$exit_code"
