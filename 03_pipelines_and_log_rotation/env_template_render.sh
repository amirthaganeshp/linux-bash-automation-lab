#!/usr/bin/env bash
set -euo pipefail

# Renders {{VAR}} placeholders in a template file from current environment variables.
# Fails with exit code 3 if any {{VAR}} placeholder remains unresolved.
usage() {
  cat <<'EOF'
Usage: env_template_render.sh --template <file> [--out <file>]
EOF
}

TEMPLATE=""
OUT_FILE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --template)
      TEMPLATE="$2"
      shift 2
      ;;
    --out)
      OUT_FILE="$2"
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

[[ -n "$TEMPLATE" && -f "$TEMPLATE" ]] || { printf 'Template not found: %s\n' "$TEMPLATE" >&2; exit 2; }

rendered="$(cat "$TEMPLATE")"

while IFS= read -r token; do
  key="${token#\{\{}"
  key="${key%\}\}}"
  if [[ -z "${!key+x}" ]]; then
    printf 'Missing required environment variable: %s\n' "$key" >&2
    exit 3
  fi
  val="${!key}"
  rendered="${rendered//"$token"/"$val"}"
done < <(grep -oE '\{\{[A-Za-z_][A-Za-z0-9_]*\}\}' "$TEMPLATE" | sort -u || true)

if [[ -n "$OUT_FILE" ]]; then
  printf '%s\n' "$rendered" > "$OUT_FILE"
else
  printf '%s\n' "$rendered"
fi
