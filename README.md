# Linux Bash & Automation Lab — Visual Reference & Strict-Mode Playbook

Visually explained Linux & strict-Bash guides paired with `shellcheck`-clean scripts for quoting, arrays, `getopts` CLIs, `umask` permissions, log rotation, templating, and `systemd`/`cron` watchdogs.

**Live Interactive Visual Lab:** https://amirthaganeshp.github.io/linux-bash-automation-lab/

---

## Segmented Curriculum (Visual `.md` Guides + Tested Scripts)

| Module | Topic Guides (`.md`) | Scripts & Examples |
|---|---|---|
| [`00_linux_commands_basics/`](00_linux_commands_basics/README.md) | [9 Automation Core Principles](00_linux_commands_basics/01_automation_core_principles.md) · [Bash Anatomy, Loops & Functions](00_linux_commands_basics/README.md) | [basics_walkthrough.sh](00_linux_commands_basics/basics_walkthrough.sh), [script_template.sh](00_linux_commands_basics/script_template.sh) |
| [`01_shell_basics_and_quoting/`](01_shell_basics_and_quoting/README.md) | [01 Strict Mode (`set -euo pipefail`) & Quoting](01_shell_basics_and_quoting/01_strict_mode_quoting_and_arrays.md) · [02 `getopts` & `trap` Cleanup](01_shell_basics_and_quoting/02_getopts_cli_parsing_and_traps.md) | [vars_quoting_arrays.sh](01_shell_basics_and_quoting/vars_quoting_arrays.sh), [getopts_template.sh](01_shell_basics_and_quoting/getopts_template.sh) |
| [`02_users_permissions_and_files/`](02_users_permissions_and_files/README.md) | [01 `umask` Bit Math & Space-Safe `find -print0`](02_users_permissions_and_files/01_umask_permissions_and_safe_find.md) | [acl_umask_lab.sh](02_users_permissions_and_files/acl_umask_lab.sh) |
| [`03_pipelines_and_log_rotation/`](03_pipelines_and_log_rotation/README.md) | [01 `gzip` Log Rotation & Strict Config Templating](03_pipelines_and_log_rotation/01_log_rotation_and_config_templates.md) | [rotate_logs.sh](03_pipelines_and_log_rotation/rotate_logs.sh), [env_template_render.sh](03_pipelines_and_log_rotation/env_template_render.sh) |
| [`04_systemd_cron_and_watchdogs/`](04_systemd_cron_and_watchdogs/README.md) | [01 `systemd` Timers vs `cron` & JSON Watchdogs](04_systemd_cron_and_watchdogs/01_systemd_timers_cron_and_watchdogs.md) | [health_watchdog.sh](04_systemd_cron_and_watchdogs/health_watchdog.sh), [watchdog.service](04_systemd_cron_and_watchdogs/examples/watchdog.service) |
| [`05_daily_automation_playbooks/`](05_daily_automation_playbooks/README.md) | [01 Workspace, Sync, Downloads & Clipboard](05_daily_automation_playbooks/01_workspace_sync_and_downloads_sorting.md) · [02 Media, EXIF, Maintenance, `udev` & Alerts](05_daily_automation_playbooks/02_media_metadata_maintenance_hardware_alerts.md) | 10 real-world daily Linux automation playbooks |

---

## Running Tests

```bash
bash tests/run_tests.sh
```
