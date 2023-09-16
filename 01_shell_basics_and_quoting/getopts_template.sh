#!/usr/bin/env bash
set -euo pipefail

# Reusable getopts CLI template with strict validation and clean exit codes.
usage() {
  cat <<'EOF'
Usage: getopts_template.sh -n <job_name> [-r <retries>] [-d]
  -n  Job name (required, alphanumeric/underscore/dash)
  -r  Retry count (default: 3)
  -d  Dry-run mode
  -h  Show help
EOF
}

JOB_NAME=""
RETRIES=3
DRY_RUN=0

while getopts ":n:r:dh" opt; do
  case "$opt" in
    n) JOB_NAME="$OPTARG" ;;
    r) RETRIES="$OPTARG" ;;
    d) DRY_RUN=1 ;;
    h)
      usage
      exit 0
      ;;
    :)
      printf 'Option -%s requires an argument.\n' "$OPTARG" >&2
      exit 2
      ;;
    \?)
      printf 'Invalid option: -%s\n' "$OPTARG" >&2
      exit 2
      ;;
  esac
done
shift $(( OPTIND - 1 ))

if [[ -z "$JOB_NAME" ]]; then
  printf 'Error: -n <job_name> is required.\n' >&2
  exit 2
fi

if [[ ! "$JOB_NAME" =~ ^[A-Za-z0-9_-]+$ ]]; then
  printf 'Error: job_name must match ^[A-Za-z0-9_-]+$\n' >&2
  exit 2
fi

if [[ ! "$RETRIES" =~ ^[0-9]+$ ]] || (( RETRIES < 1 )); then
  printf 'Error: -r retries must be a positive integer.\n' >&2
  exit 2
fi

printf 'job=%s retries=%d dry_run=%d extra_args=%d\n' "$JOB_NAME" "$RETRIES" "$DRY_RUN" "$#"
