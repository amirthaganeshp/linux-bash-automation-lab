# 04.1 · `systemd` Timers vs `cron` & Health Watchdogs

## What They Mean & Why We Need Them
`cron` runs commands silently and sends emails on failures nobody reads, whereas **`systemd` Timers + Service Units** give centralized **`journalctl`** logs, automatic retry policies (`Restart=on-failure`), `MemoryMax=` sandboxing, and `Persistent=true` catch-up if the server was rebooted during a scheduled window!

---

## 1. Visual Scheduling Architecture (`examples/watchdog.timer` → `examples/watchdog.service`)

```mermaid
flowchart LR
  Timer["watchdog.timer (OnCalendar=*:0/5, Persistent=true)"] --> Service["watchdog.service (Type=oneshot, User=app)"]
  Service --> Script["health_watchdog.sh (Checks disk, HTTP, processes)"]
  Script -- Journal --> Logs["journalctl -u watchdog -n 50"]
```

| Feature | `cron` (`crontab -e`) | `systemd` `.timer` + `.service` |
|---|---|---|
| **Missed Run Catch-up** | Skips missed jobs while off | **`Persistent=true`** runs missed job right after boot! |
| **Centralized Logs** | Needs manual `>> log 2>&1` + logrotate | Built into **`journalctl -u unit`** automatically |
| **Resource Limits / Locking** | Needs manual `flock` + `ulimit` | Built-in single-instance `oneshot` + `MemoryMax=` / `CPUQuota=` |
| **Cron Field Order** | `min hour day-of-month month day-of-week` | Human-readable `OnCalendar=daily` or `*:0/5` |
