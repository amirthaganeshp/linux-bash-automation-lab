# 05.2 · Media Drop-Folder, EXIF Scrub, Maintenance, `udev` & Web Alerts

Event-driven watchers, privacy-safe photo pipelines, unattended OS patching, hardware triggers, and desktop outage alerts.

---

## 6. Drop-Folder Media Conversion (`inotifywait` + `ffmpeg`)
**When to Use:** Drop screen recordings or WAVs into `~/MediaDrop/inbox` and have them auto-transcoded to lightweight H.264 `.mp4` (or resized WebP) without opening heavy video editors.

```bash
#!/usr/bin/env bash
set -euo pipefail

INBOX="${HOME}/MediaDrop/inbox"
OUT="${HOME}/MediaDrop/ready"
DONE="${HOME}/MediaDrop/processed"
mkdir -p "$INBOX" "$OUT" "$DONE"

# Event trigger: react the instant a copied/moved file finishes closing!
inotifywait -m -e close_write -e moved_to --format '%f' "$INBOX" | while IFS= read -r fname; do
  src="${INBOX}/${fname}"
  base="${fname%.*}"
  [[ -f "$src" ]] || continue

  case "${fname##*.}" in
    mov|mkv|avi)
      ffmpeg -nostdin -y -i "$src" -c:v libx264 -crf 23 -c:a aac "${OUT}/${base}.mp4"
      mv -n "$src" "$DONE/"
      ;;
  esac
done
```

---

## 7. Metadata Scrubbing & Bulk Renaming (`exiftool`)
**When to Use:** Remove GPS coordinates, camera serial numbers, and timestamps before uploading photos publicly, and normalize names (`IMG_0421.jpg` → `2026-12-15_0421.jpg`).

```bash
#!/usr/bin/env bash
set -euo pipefail

PHOTO_DIR="${1:?Usage: scrub_rename.sh <photo_dir>}"
idx=1
shopt -s nullglob nocaseglob

for pic in "$PHOTO_DIR"/*.{jpg,jpeg,png}; do
  date_prefix="$(date -r "$pic" +"%Y-%m-%d")"
  exiftool -overwrite_original -all= "$pic" >/dev/null
  new_name="${PHOTO_DIR}/${date_prefix}_photo_$(printf '%03d' "$idx").${pic##*.}"
  [[ "$pic" != "$new_name" && ! -e "$new_name" ]] && mv "$pic" "$new_name"
  idx=$((idx + 1))
done
```

---

## 8. Unattended System Maintenance
**When to Use:** Automate OS security upgrades, Flatpak app updates, stale Docker cache pruning, and journal log vacuuming overnight cleanly under a lock.

```bash
#!/usr/bin/env bash
set -euo pipefail

exec 9>/var/lock/nightly-maint.lock
flock -n 9 || { echo "Maintenance already running" >&2; exit 0; }

if command -v apt-get >/dev/null; then
  DEBIAN_FRONTEND=noninteractive apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get upgrade -yq
  apt-get autoremove -yq
elif command -v dnf >/dev/null; then
  dnf upgrade -y --refresh
fi

command -v flatpak >/dev/null && flatpak update -y --noninteractive
command -v docker  >/dev/null && docker system prune -af --filter "until=168h"
journalctl --vacuum-time=14d
```

---

## 9. Power & Hardware Event Triggers (`udev`)
**When to Use:** Automatically kick off an external-drive `rsync` backup the second you plug in your encrypted USB SSD, or enable battery-saver profiles when unplugging the charger.

```udev
# /etc/udev/rules.d/99-usb-autobackup.rules
# Reload after editing: sudo udevadm control --reload-rules
ACTION=="add", SUBSYSTEM=="block", ENV{ID_FS_UUID}=="A1B2-C3D4", TAG+="systemd", ENV{SYSTEMD_WANTS}="usb-backup.service"

# Power trigger example: switch CPU governor when AC charger disconnects
SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_ONLINE}=="0", RUN+="/usr/local/bin/battery-saver.sh"
```

---

## 10. Desktop Alerts & Web Watchers (`curl` + `notify-send`)
**When to Use:** Monitor a local dev service, API endpoint, or restock page via `cron`/`systemd` timer and pop a desktop notification *only when status changes* (no alert spam!).

```bash
#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://localhost:8080/health}"
STATE_FILE="/tmp/watcher_$(printf '%s' "$URL" | md5sum | cut -d' ' -f1).state"
prev_state="$(cat "$STATE_FILE" 2>/dev/null || echo "UNKNOWN")"

if curl -sSf --max-time 5 "$URL" >/dev/null 2>&1; then
  curr_state="UP"
else
  curr_state="DOWN"
fi

if [[ "$curr_state" != "$prev_state" ]]; then
  printf '%s' "$curr_state" > "$STATE_FILE"
  notify-send -u "$([[ "$curr_state" == "DOWN" ]] && echo critical || echo normal)" \
    "Endpoint Watcher: $curr_state" "$URL transitioned $prev_state -> $curr_state"
fi
```
