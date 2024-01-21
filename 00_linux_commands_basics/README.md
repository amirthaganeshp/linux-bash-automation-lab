# Linux & Bash Automation Commands Basics

Quick-reference guide to core Linux administration, Bash scripting primitives, `systemd`/`journalctl`, and scheduling commands.

## 1. Everyday Linux Shell Commands

| Command | Example | Purpose |
|---|---|---|
| `pwd` / `ls` | `ls -lah /var/log` | Show working directory and detailed file listing |
| `mkdir` / `cp` / `mv` | `mkdir -p /opt/app && cp -a src/. /opt/app/` | Create nested dirs and copy preserving perms |
| `chmod` / `chown` | `chmod 0750 job.sh && chown app:app job.sh` | Set executable permissions and ownership |
| `umask` | `umask 0027` | Set default permission mask for newly created files |
| `find` | `find /var/log -type f -name '*.gz' -mtime +30 -delete` | Find and clean old files |
| `grep` | `grep -rnE 'FATAL\|ERROR' /var/log/app/` | Search recursively with extended regex |
| `head` / `tail` | `tail -n 100 -F /var/log/app/app.log` | Inspect and follow live logs across rotations |
| `df` / `du` | `df -h && du -sh /var/log/* \| sort -h` | Inspect disk capacity and folder sizes |

## 2. Bash Scripting Essentials

| Construct | Example | Purpose |
|---|---|---|
| Strict mode | `set -euo pipefail` | Exit on error, unset variable, or failed pipe stage |
| Default value | `ENV="${APP_ENV:-dev}"` | Fallback when variable is unset or empty |
| Indexed array | `items=("a b" "c"); printf '%s\n' "${items[@]}"` | Iterate items safely without word-splitting |
| Associative array | `declare -A map=([dev]=7 [prod]=30)` | Key-value lookup table (Bash 4+) |
| Exit trap | `trap 'rm -rf "$tmp"' EXIT` | Guarantee temp cleanup on normal exit or failure |
| Here-doc | `cat <<'EOF' > conf` | Write multi-line literal blocks (`'EOF'` skips expansion) |
| Process substitution | `while read -r line; do ...; done < <(cmd)` | Read command output without subshell variable loss |

## 3. Users, Services (`systemd`) & Scheduling (`cron`)

| Command | Example | Purpose |
|---|---|---|
| `id` / `whoami` / `groups` | `id appuser` | Inspect current user, UID/GID, and groups |
| `useradd` / `usermod` | `sudo useradd --system --no-create-home appuser` | Create non-login service account |
| `systemctl` | `sudo systemctl enable --now watchdog.timer` | Enable & start a unit or timer immediately |
| `systemctl list-timers` | `systemctl list-timers --all` | Check next/last trigger times for active timers |
| `journalctl` | `journalctl -u watchdog.service -n 50 --no-pager` | Inspect `systemd` service logs |
| `crontab` | `crontab -l` / `crontab -e` | List or edit user cron schedule |
| `flock` | `flock -n /tmp/job.lock /usr/local/bin/job.sh` | Prevent overlapping cron executions |

## Runnable Walkthrough

```bash
bash 00_linux_commands_basics/basics_walkthrough.sh
```
