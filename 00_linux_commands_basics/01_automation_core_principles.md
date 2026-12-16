# 00.1 · Core Principles of Linux Automation (The 9 Foundations)

Before writing cron jobs, watchers, or deployment scripts, every reliable Linux automation workflow builds on **9 engineering principles**.

---

## 1. Visual Architecture of Reliable Automation

```mermaid
flowchart LR
  Trig["5. Trigger (Time: cron/systemd OR Event: inotify/udev)"] --> Iso["4. Clean Isolated Env (explicit PATH/cwd)"]
  Iso --> Strict["3. Fail-Fast & Exit Codes (set -euo pipefail)"]
  Strict --> Idem["1. Idempotent Steps (mkdir -p, ln -sfn, lock)"]
  Idem --> Streams["2. Stdout Data | Stderr Errors >&2"]
  Streams --> Trap["7. trap cleanup EXIT/INT/TERM"]
  Trap --> Obs["9. Structured Logs + 8. Least Privilege Secrets"]
```

---

## 2. All 9 Principles Explained (With Bad vs. Reliable Bash)

### 1. Idempotency
Running a script **1 time or 100 times** produces the exact same end state without errors or duplicated config lines.
- **Breaks:** `mkdir /opt/app/logs` (fails on run #2!) or `echo "export FOO=1" >> ~/.bashrc` (appends 100 copies!).
- **Clean:**
  ```bash
  mkdir -p /opt/app/logs
  ln -sfn /opt/releases/v2 /opt/app/current
  grep -qxF 'export FOO=1' "$cfg" || echo 'export FOO=1' >> "$cfg"
  ```

### 2. Standard Streams (`stdin` `0`, `stdout` `1`, `stderr` `2`)
Separate normal pipeline data (`stdout`) from warnings/errors (`stderr`) so downstream `grep | awk | jq` parsers never ingest error messages as data!
```bash
printf '{"status":"ok"}\n'                   # stdout (fd 1) -> safe for piping into jq
printf 'ERROR: missing input file\n' >&2     # stderr (fd 2) -> stays on console/error log!
```

### 3. Exit Codes & Fail-Fast Execution
Every command returns an integer status (`0` = success, `1–255` = failure). Without strict mode, Bash blindly keeps deleting or deploying even after `cd` or `curl` failed!
```bash
#!/usr/bin/env bash
set -euo pipefail   # -e: stop on error | -u: stop on unset $VAR | pipefail: catch pipe breaks
```

### 4. Environment Isolation (Statelessness)
`cron` and `systemd` run in bare environments—never assume user aliases, `~/.bashrc`, or working directory `pwd`.
```bash
PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
LC_ALL=C
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
```

### 5. Execution Triggers: Time-Based vs. Event-Based
| Trigger Type | When to Use | Tooling Examples |
|---|---|---|
| **Time-Based (Polling/Batch)** | Nightly backups, hourly syncs, log compaction | `cron` (`0 2 * * *`), `systemd.timer` (`Persistent=true`) |
| **Event-Based (Reactive)** | Run instantly when a file lands, USB mounts, or HTTP webhook fires | `inotifywait`, `systemd.path`, `udev` rules, webhooks |

### 6. Declarative vs. Imperative Abstraction
| Style | Defines What? | Examples | Best Fit |
|---|---|---|---|
| **Imperative** | Step-by-step **how** to run commands in sequence | Bash scripts, Python CLIs | One-off pipelines, custom glues, local utilities |
| **Declarative** | Desired **end state** (engine reconciles diff!) | Dockerfiles, Kubernetes YAML, Ansible, `systemd` units | Infrastructure provisioning, reproducible fleet state |

### 7. Signal Handling & Cleanup (`trap`)
Register `trap` handlers so temp directories and lock files clean up even when aborted via `Ctrl+C` (`SIGINT`), `SIGTERM`, or `set -e` errors:
```bash
tmp_dir="$(mktemp -d)"
cleanup() { rm -rf "$tmp_dir"; }
trap cleanup EXIT INT TERM
```

### 8. Least Privilege & Secret Management
Never embed API tokens in scripts committed to Git, and never run routine user automation as `root` when a scoped service account works.
```bash
# Load secrets from a 0600 file or systemd LoadCredential, NEVER hardcoded!
[[ -f "/etc/myapp/secrets.env" ]] && source "/etc/myapp/secrets.env"
chmod 600 /etc/myapp/secrets.env
```

### 9. Observability & Structured Logging
Unattended scripts must log **ISO-8601 timestamps**, **context/PID**, and **outcomes** so failures are searchable without guesswork:
```bash
log_json() {
  local level="$1" msg="$2"
  printf '{"ts":"%s","level":"%s","pid":%d,"msg":"%s"}\n' \
    "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" "$level" "$$" "$msg" >&2
}
```
