# 04 · `systemd` Services, Timers, `cron` & Health Watchdogs

Schedule resilient background automation with `systemd` `.service`/`.timer` units, `cron`, `flock` overlap prevention, and structured JSON watchdogs.

## Guides & Examples
- **[01_systemd_timers_cron_and_watchdogs.md](01_systemd_timers_cron_and_watchdogs.md)** — `systemd` Timers (`Persistent=true`, `journalctl`) vs `cron` comparison, and JSON health watchdog anatomy.
- Script & Examples: [health_watchdog.sh](health_watchdog.sh) · [watchdog.service](examples/watchdog.service) · [watchdog.timer](examples/watchdog.timer) · [crontab.example](examples/crontab.example)
