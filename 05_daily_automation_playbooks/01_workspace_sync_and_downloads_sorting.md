# 05.1 · Workspace, Sync, Downloads, Screenshots & Clipboard Pipelines

Concrete daily automation scripts following strict Bash mode (`set -euo pipefail`) and idempotency.

---

## 1. Workspace Bootstrapping
**When to Use:** Launch your code editor, Docker DB/API stack, health-wait check, and browser tabs cleanly in one command instead of clicking 6 windows every morning.

```bash
#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${HOME}/workspace/analytics-api"
cd "$PROJECT_DIR"

# 1. Open IDE in background & start Docker Compose dependencies
code "$PROJECT_DIR" >/dev/null 2>&1 &
docker compose up -d postgres redis api

# 2. Wait until local API healthcheck responds 200 before opening browser tabs
until curl -sf http://localhost:8000/healthz >/dev/null; do
  sleep 1
done

xdg-open "http://localhost:8000/docs" >/dev/null 2>&1 &
xdg-open "http://localhost:3000" >/dev/null 2>&1 &
```

---

## 2. Automated Dotfile & Notes Sync
**When to Use:** Back up `~/.config`, dotfiles, or Obsidian/Markdown notes automatically on a `systemd` timer without creating empty commits.

```bash
#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="${HOME}/notes-vault"
cd "$REPO_DIR"

# Idempotency check: exit cleanly if nothing changed!
if [[ -z "$(git status --porcelain)" ]]; then
  exit 0
fi

git add -A
git commit -m "chore(sync): auto-backup $(date -u +'%Y-%m-%dT%H:%M:%SZ')"
git push origin main
```

---

## 3. Smart Downloads Sorting
**When to Use:** Keep `~/Downloads` tidy by routing documents, images, and archives into dedicated folders and purging installer files older than 30 days.

```bash
#!/usr/bin/env bash
set -euo pipefail

DL="${HOME}/Downloads"
mkdir -p "$DL"/{Docs,Images,Archives,Code}

shopt -s nullglob nocaseglob
for f in "$DL"/*; do
  [[ -f "$f" ]] || continue
  case "${f##*.}" in
    pdf|docx|xlsx|csv)       mv -n "$f" "$DL/Docs/" ;;
    png|jpg|jpeg|webp|svg)   mv -n "$f" "$DL/Images/" ;;
    zip|tar|gz|xz|7z)        mv -n "$f" "$DL/Archives/" ;;
    py|sh|sql|json|yaml)     mv -n "$f" "$DL/Code/" ;;
  esac
done

# Delete old installers safely (>30 days)
find "$DL" -maxdepth 1 -type f \( -name "*.deb" -o -name "*.rpm" -o -name "*.AppImage" \) -mtime +30 -delete
```

---

## 4. Screenshot Compression & Renaming
**When to Use:** Automatically compress bulky `Screenshot from 2026-...png` captures (`1–3 MB`) down into lightweight `.webp` files (`~80 KB`) with clean sortable timestamps.

```bash
#!/usr/bin/env bash
set -euo pipefail

SHOTS="${HOME}/Pictures/Screenshots"
mkdir -p "$SHOTS/compressed"

shopt -s nullglob
for img in "$SHOTS"/*.png; do
  ts="$(date -r "$img" +"%Y%m%d_%H%M%S")"
  out="$SHOTS/compressed/shot_${ts}.webp"
  [[ -e "$out" ]] && continue
  cwebp -q 82 -quiet "$img" -o "$out" && rm -f "$img"
done
```

---

## 5. Clipboard Text Pipelines (`wl-paste` / `xclip`)
**When to Use:** Bind a keyboard shortcut (`Super+Shift+J`) to instantly pretty-print messy JSON or strip tracking tags directly inside your clipboard!

```bash
#!/usr/bin/env bash
set -euo pipefail

# Wayland example (for X11 replace wl-paste / wl-copy with `xclip -o -sel clip` / `xclip -i -sel clip`)
raw="$(wl-paste --no-newline)"

if formatted="$(printf '%s' "$raw" | jq '.' 2>/dev/null)"; then
  printf '%s' "$formatted" | wl-copy
  notify-send "Clipboard" "Formatted valid JSON cleanly"
else
  # Strip ?utm_... tracking query parameters from copied URLs
  cleaned="$(printf '%s' "$raw" | sed -E 's/[?&]utm_[^&]+//g')"
  printf '%s' "$cleaned" | wl-copy
  notify-send "Clipboard" "Cleaned copied URL/text"
fi
```
