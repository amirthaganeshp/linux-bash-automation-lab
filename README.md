# Linux Bash & Automation Lab

Hands-on Linux fundamentals, strict Bash scripting patterns, log-rotation & config-rendering pipelines, and `systemd`/`cron` automation workflows—tested with `shellcheck` and an automated Bash test suite.

**Live Interactive Visual Lab:** https://amirthaganeshp.github.io/linux-bash-automation-lab/

## Modules

| Module | Files | Focus |
|---|---|---|
| `00_linux_commands_basics` | [README.md](00_linux_commands_basics/README.md), [basics_walkthrough.sh](00_linux_commands_basics/basics_walkthrough.sh) | Core Linux, Bash strict-mode, `systemd`, `journalctl`, and `cron` command cheat sheet |
| `01_shell_basics_and_quoting` | [vars_quoting_arrays.sh](01_shell_basics_and_quoting/vars_quoting_arrays.sh), [getopts_template.sh](01_shell_basics_and_quoting/getopts_template.sh) | Strict mode (`set -euo pipefail`), quoting, parameter expansion, indexed/associative arrays, `getopts` CLI pattern |
| `02_users_permissions_and_files` | [acl_umask_lab.sh](02_users_permissions_and_files/acl_umask_lab.sh) | Octal/symbolic permission decoder, `umask` defaults, safe `find -print0` batching |
| `03_pipelines_and_log_rotation` | [rotate_logs.sh](03_pipelines_and_log_rotation/rotate_logs.sh), [env_template_render.sh](03_pipelines_and_log_rotation/env_template_render.sh) | Threshold log rotation + `gzip` retention pruning; strict `{{KEY}}` config template renderer |
| `04_systemd_cron_and_watchdogs` | [health_watchdog.sh](04_systemd_cron_and_watchdogs/health_watchdog.sh), [watchdog.service](04_systemd_cron_and_watchdogs/examples/watchdog.service), [watchdog.timer](04_systemd_cron_and_watchdogs/examples/watchdog.timer) | Structured JSON health watchdog, alerting dry-run, `systemd` timer & `cron` scheduling examples |

## Running Tests

```bash
bash tests/run_tests.sh
```
