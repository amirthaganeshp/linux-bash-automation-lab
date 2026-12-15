# 01 · Strict Bash Mode, Quoting, Arrays & `getopts` CLIs

Eliminate silent failures and word-splitting bugs with `set -euo pipefail`, double quoting `"${var}"`, safe array loops `"${arr[@]}"`, and POSIX `getopts` argument parsing.

## Guides & Scripts
- **[01_strict_mode_quoting_and_arrays.md](01_strict_mode_quoting_and_arrays.md)** — What `set -euo pipefail` stops, why unquoted `$var` breaks spaces, and associative arrays (`declare -A`).
- **[02_getopts_cli_parsing_and_traps.md](02_getopts_cli_parsing_and_traps.md)** — Visual anatomy of `getopts ":e:vd"` + `shift $((OPTIND - 1))` + `trap cleanup EXIT`.
- Scripts: [vars_quoting_arrays.sh](vars_quoting_arrays.sh) · [getopts_template.sh](getopts_template.sh)
