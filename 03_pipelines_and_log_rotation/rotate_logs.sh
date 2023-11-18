#!/usr/bin/env bash
set -euo pipefail

# Rotates log files exceeding --max-bytes, compresses archives with gzip, and prunes old copies.
usage() {
  cat <<'EOF'
Usage: rotate_logs.sh --file <path> [--max-bytes <n>] [--keep <n>] [--dry-run]
EOF
}

LOG_FILE=""
MAX_BYTES=1024
KEEP=3
DRY_RUN=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --file)
      LOG_FILE="$2"
      shift 2
      ;;
    --max-bytes)
      MAX_BYTES="$2"
      shift 2
      ;;
    --keep)
      KEEP="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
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

[[ -n "$LOG_FILE" ]] || { printf 'Error: --file is required.\n' >&2; exit 2; }
[[ -f "$LOG_FILE" ]] || { printf 'Error: log file not found: %s\n' "$LOG_FILE" >&2; exit 1; }

size_bytes="$(wc -c < "$LOG_FILE" | tr -d ' ')"
if (( size_bytes < MAX_BYTES )); then
  printf 'skip=under_threshold size_bytes=%s max_bytes=%s\n' "$size_bytes" "$MAX_BYTES"
  exit 0
fi

stamp="$(date -u +%Y%m%dT%H%M%SZ)"
rotated="${LOG_FILE}.${stamp}"
archive="${rotated}.gz"

if (( DRY_RUN == 1 )); then
  printf '[dry-run] rotate=%s -> %s keep=%d\n' "$LOG_FILE" "$archive" "$KEEP"
  exit 0
fi

cp "$LOG_FILE" "$rotated"
: > "$LOG_FILE"
gzip -f "$rotated"
printf 'rotated=%s\n' "$archive"

log_dir="$(dirname "$LOG_FILE")"
base_name="$(basename "$LOG_FILE")"
mapfile -t archives < <(find "$log_dir" -maxdepth 1 -type f -name "${base_name}.*.gz" | LC_ALL=C sort)

total="${#archives[@]}"
if (( total > KEEP )); then
  prune_count=$(( total - KEEP ))
  for (( i = 0; i < prune_count; i++ )); do
    rm -f "${archives[$i]}"
    printf 'pruned=%s\n' "${archives[$i]}"
  done
fi
