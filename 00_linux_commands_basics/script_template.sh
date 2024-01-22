#!/usr/bin/env bash
set -euo pipefail

# Copy-ready Bash automation script template:
# shebang -> strict mode -> defaults -> usage -> helpers -> main "$@"
SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"
TARGET_ENV="${APP_ENV:-dev}"
DRY_RUN=0
WORK_DIR=""

cleanup() {
  if [[ -n "$WORK_DIR" && -d "$WORK_DIR" ]]; then
    rm -rf "$WORK_DIR"
  fi
}
trap cleanup EXIT

usage() {
  cat <<EOF
Usage: $SCRIPT_NAME [--env <name>] [--dry-run] [-h|--help]
Starter template for safe, shellcheck-clean Bash automation scripts.
EOF
}

log_info() {
  printf '%s [INFO] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*"
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --env)
        TARGET_ENV="${2:-}"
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
        printf 'Unknown option: %s\n' "$1" >&2
        usage >&2
        exit 2
        ;;
    esac
  done
}

main() {
  WORK_DIR="$(mktemp -d)"
  parse_args "$@"
  log_info "Starting task env=$TARGET_ENV dry_run=$DRY_RUN work_dir=$WORK_DIR"
}

main "$@"
