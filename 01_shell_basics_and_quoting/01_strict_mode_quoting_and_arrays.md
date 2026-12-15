# 01.1 · Strict Mode (`set -euo pipefail`), Quoting & Arrays ([`vars_quoting_arrays.sh`](vars_quoting_arrays.sh))

## What They Mean & Why We Need Them
By default, Bash ignores failed commands mid-script, expands missing `$UNDEFINED_DIR` into empty string (`rm -rf /$UNDEFINED_DIR/*` disaster!), and splits `"my file.txt"` into two broken words. Four words at the top of every automation script stop 90% of Bash production outages!

---

## 1. Visual Breakdown of Strict Mode & Quoting

```text
set -euo pipefail
    ││└─ pipefail : Fail pipeline grep | awk if grep fails (not only last command!)
    │└── -u       : Treat unset $VAR as an immediate fatal error!
    └─── -e       : Exit script on first non-zero command status
IFS=$'\n\t'       : Split only on newlines/tabs (prevent spaces from splitting paths)
```

| Syntax | Expands Variables? | Splits on Spaces? | When to Use |
|---|---|---|---|
| `$file` | Yes | **YES (Bug!)** | **Never** for filenames or arguments! |
| `'$file'` | **No** (literal `$file`) | No | Exact regexes (`awk '$1 > 0'`), literal strings |
| `"$file"` | **Yes** | **No** | Standard safe variable usage everywhere |
| `"${files[@]}"` | **Yes** (1 element per arg) | **No** | Iterating arrays (`for f in "${files[@]}"; do ...`) |
| `${VAR:-default}` | Safe default fallback | Safe when quoted | Optional env vars (`PORT="${PORT:-8080}"`) |
