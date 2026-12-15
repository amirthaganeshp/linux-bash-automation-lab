# 03.1 · Log Rotation (`gzip`) & Strict Config Templating

## What They Mean & Why We Need Them
Unbounded app logs eventually fill `100%` of `/var/log`, crashing databases silently. Meanwhile, hardcoding environment secrets (`DB_HOST`, `API_URL`) inside git files breaks deploys. **Threshold log rotation** archives oversized logs safely while **strict `{{KEY}}` rendering** rejects deploys if any placeholder stays unreplaced!

---

## 1. Visual Pipelines ([`rotate_logs.sh`](rotate_logs.sh) · [`env_template_render.sh`](env_template_render.sh))

```mermaid
flowchart LR
  Log["app.log"] --> Size{"size >= max_bytes?"}
  Size -- Yes --> CopyTrunc["Copy -> truncate original : > app.log (no PID restart needed!)"]
  CopyTrunc --> Gzip["gzip -> app.log.1.gz"]
  Gzip --> Prune["Delete archives older than retention count"]
```

- **Why copy + truncate (`: > app.log`) or signal reload?** Simply moving `mv app.log app.log.1` leaves an open file descriptor writing to the renamed file (`app.log.1`) unless the daemon handles `SIGHUP`!
- **Strict Templating Guard:** After rendering `{{KEY}}`, assert `grep -E '\{\{[^}]+\}\}' out.conf` matches **zero** leftovers so broken configs never deploy!
