#!/usr/bin/env bash
set -euo pipefail

# Explains octal permissions, umask effective defaults, and runs safe find -print0 scans.
usage() {
  cat <<'EOF'
Usage: acl_umask_lab.sh [--mode <octal>] [--umask <octal>] [--scan <dir>]
Examples:
  acl_umask_lab.sh --mode 0750 --umask 0027
  acl_umask_lab.sh --scan ./data
EOF
}

MODE="0750"
UMASK_VAL="0022"
SCAN_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode)
      MODE="$2"
      shift 2
      ;;
    --umask)
      UMASK_VAL="$2"
      shift 2
      ;;
    --scan)
      SCAN_DIR="$2"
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

octal_to_rwx() {
  local digit="$1"
  local out=""
  (( (digit & 4) != 0 )) && out+="r" || out+="-"
  (( (digit & 2) != 0 )) && out+="w" || out+="-"
  (( (digit & 1) != 0 )) && out+="x" || out+="-"
  printf '%s' "$out"
}

decode_mode() {
  local raw="${1#0}"
  [[ "$raw" =~ ^[0-7]{3}$ ]] || { printf 'Invalid 3-digit octal mode: %s\n' "$1" >&2; exit 2; }
  local u="${raw:0:1}" g="${raw:1:1}" o="${raw:2:1}"
  printf '%s%s%s' "$(octal_to_rwx "$u")" "$(octal_to_rwx "$g")" "$(octal_to_rwx "$o")"
}

mask_clean="${UMASK_VAL#0}"
[[ "$mask_clean" =~ ^[0-7]{3}$ ]] || { printf 'Invalid umask: %s\n' "$UMASK_VAL" >&2; exit 2; }
file_eff=$(printf '%03o' "$(( 8#666 & ~8#$mask_clean ))")
dir_eff=$(printf '%03o' "$(( 8#777 & ~8#$mask_clean ))")

printf 'mode=%s symbolic=%s umask=%s default_file=%s default_dir=%s\n' \
  "$MODE" "$(decode_mode "$MODE")" "$UMASK_VAL" "$file_eff" "$dir_eff"

if [[ -n "$SCAN_DIR" ]]; then
  [[ -d "$SCAN_DIR" ]] || { printf 'Scan directory not found: %s\n' "$SCAN_DIR" >&2; exit 1; }
  count=0
  while IFS= read -r -d '' file_path; do
    count=$(( count + 1 ))
    printf 'file=%s\n' "$file_path"
  done < <(find "$SCAN_DIR" -type f -print0 | LC_ALL=C sort -z)
  printf 'total_files=%d\n' "$count"
fi
