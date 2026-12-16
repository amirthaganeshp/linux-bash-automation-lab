# 00 · Bash Scripting Anatomy, Loops, Functions & Template

Start here before `01_shell_basics_and_quoting`. Read **[01_automation_core_principles.md](01_automation_core_principles.md)** for the **9 Core Principles of Linux Automation** (Idempotency, Streams, Exit Codes, Isolation, Triggers, Declarative vs Imperative, `trap` Signals, Least Privilege & Observability), then learn Bash anatomy, variables, loops, `case`, functions, `demo_data/`, and `script_template.sh`.

---

## 1. Anatomy of a Bash Script

```text
my_automation.sh
├── #!/usr/bin/env bash            # 1. Shebang (portable Bash lookup via PATH)
├── set -euo pipefail              # 2. Strict mode (exit on error, unset var, pipe fail)
│
├── DEFAULT_ENV="dev"              # 3. Defaults & constants
├── work_dir="$(mktemp -d)"        # 4. Safe temp dir + cleanup trap
├── trap 'rm -rf "$work_dir"' EXIT
│
├── usage() { ... }                # 5. Helper functions (defined before calling)
├── process_file() { local f="$1"; ... }
│
├── main() {                       # 6. Main orchestration (parse flags -> loop -> call helpers)
│       ...
│   }
└── main "$@"                      # 7. Entrypoint passing all CLI args
```

---

## 2. Core Scripting Building Blocks

### Conditionals (`if / elif / else` and `case`)
```bash
if [[ "$status" == "ok" && "$count" -gt 0 ]]; then
  echo "healthy"
elif [[ "$status" == "warn" ]]; then
  echo "check logs"
else
  echo "failed" >&2
fi

case "$env_name" in
  dev|staging) retention=7 ;;
  prod)        retention=30 ;;
  *)           echo "Unknown env: $env_name" >&2; exit 2 ;;
esac
```

### Loops (`for` and `while`)
```bash
# 1. Loop over a list / array (always quote "${items[@]}")
services=("api" "worker" "scheduler")
for svc in "${services[@]}"; do
  printf 'checking %s\n' "$svc"
done

# 2. C-style numeric for-loop
for (( i = 1; i <= 3; i++ )); do
  printf 'attempt %d\n' "$i"
done

# 3. Read a file safely line-by-line with while
while IFS= read -r line; do
  printf 'row=%s\n' "$line"
done < demo_data/servers.txt
```

### Functions (Local Variables & Return Status)
```bash
# Always declare function variables with `local` to avoid polluting global scope.
is_healthy_code() {
  local code="$1"
  if (( code >= 200 && code < 300 )); then
    return 0
  fi
  return 1
}
```

---

## 3. Dummy Data, Demo Walkthrough & Script Template

Sample files live in [demo_data/](demo_data):
- [demo_data/servers.txt](demo_data/servers.txt) — hostnames & roles
- [demo_data/jobs.csv](demo_data/jobs.csv) — sample batch jobs with status codes

Run the demo script to see `for` loops, `while read`, `if/elif/else`, `case`, and functions execute on those files:

```bash
bash 00_linux_commands_basics/basics_walkthrough.sh
```

Copy [script_template.sh](script_template.sh) when starting any new Bash automation script.
