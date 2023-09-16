#!/usr/bin/env bash
set -euo pipefail

# Demonstrates Bash quoting, parameter expansion, indexed arrays, and associative arrays.
usage() {
  cat <<'EOF'
Usage: vars_quoting_arrays.sh [--env <name>] [--prefix <path>]
Demonstrates safe quoting, parameter expansion defaults, and Bash arrays.
EOF
}

ENV_NAME="${APP_ENV:-dev}"
PREFIX=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --env)
      ENV_NAME="$2"
      shift 2
      ;;
    --prefix)
      PREFIX="$2"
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

# Indexed array preserves elements containing spaces when expanded as "${services[@]}"
services=("auth api" "worker queue" "metrics collector")

# Associative array maps environment names to retention days
declare -A retention_days=(
  [dev]=7
  [staging]=14
  [prod]=30
)

days="${retention_days[$ENV_NAME]:-7}"
normalized_prefix="${PREFIX%/}"
normalized_prefix="${normalized_prefix:-/var/log/app}"

printf 'env=%s retention_days=%s log_root=%s service_count=%d\n' \
  "$ENV_NAME" "$days" "$normalized_prefix" "${#services[@]}"

for svc in "${services[@]}"; do
  slug="${svc// /-}"
  printf 'service=%s slug=%s\n' "$svc" "$slug"
done
