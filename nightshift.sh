#!/usr/bin/env bash
# nightshift: the overnight helper for Gooner. Made by Hark for Todd, Dec 2026.
# Cron runs it at midnight. If Incoming is empty it does nothing.
# Otherwise: fixit converts TV-unfriendly movies (no new ones started after 7 AM),
# then sortit moves movies and music into the libraries. Jellyfin scans on its own at 6:30 AM.
# Also: grabs YouTube links saved with  grablater LINK  (they go in ~/grab-list.txt),
# keeps yt-dlp up to date, skips converting when the drive is under 50 GB free,
# and cleans up half-finished .part files left by a crash.
# Morning: type  nightlog  to see what happened.
SCRIPTS="$HOME/scripts"
INCOMING="${SI_INCOMING:-/media/disco/Downloads/Incoming}"
LOGDIR="$HOME/nightshift-logs"
mkdir -p "$LOGDIR"
LOG="$LOGDIR/$(date +%F).log"
ln -sf "$LOG" "$LOGDIR/latest.log"
find "$LOGDIR" -name '20*.log' -mtime +30 -delete 2>/dev/null
eval "$(grep -E '^export SI_NEVER=' "$HOME/.bashrc" 2>/dev/null)"
export FIX_STOP_HOUR=7

exec 9>/tmp/nightshift.lock
flock -n 9 || exit 0
{
  echo "=== nightshift $(date '+%a %b %d %Y %I:%M %p') ==="
  if [ ! -d "$INCOMING" ]; then echo "Incoming not found. Is the drive mounted? Nothing done."; exit 0; fi
  if pgrep -f "fixit.py|sort_incoming.py" >/dev/null; then echo "fixit or sortit is already running by hand. Skipping tonight."; exit 0; fi

  # Keep yt-dlp fresh (YouTube breaks old versions)
  [ -x "$HOME/.local/bin/yt-dlp" ] && "$HOME/.local/bin/yt-dlp" -U 2>&1 | tail -n 1

  # Grab list
  LIST="$HOME/grab-list.txt"
  if [ -s "$LIST" ]; then
    echo; echo "--- grab list ---"
    mv "$LIST" "$LIST.working"
    while IFS= read -r link; do
      link="$(echo "$link" | xargs)"
      [ -z "$link" ] && continue
      case "$link" in \#*) continue;; esac
      if bash "$SCRIPTS/grab.sh" "$link" >/dev/null 2>&1; then
        echo "  grabbed  $link"; echo "$link" >> "$HOME/grab-list-done.txt"
      else
        echo "  FAILED   $link  (kept for tomorrow night)"; echo "$link" >> "$LIST"
      fi
    done < "$LIST.working"
    rm -f "$LIST.working"
  fi

  # Clean up crumbs: half-finished conversions older than a day
  find "$INCOMING" /media/disco/Video/Media/Movies -name '*.part.mkv' -mtime +0 -print -delete 2>/dev/null | sed 's/^/  removed leftover /'

  if [ -z "$(ls -A "$INCOMING" 2>/dev/null | grep -v '^\.')" ]; then echo; echo "Incoming is empty. Nothing to convert or sort."; echo "=== finished $(date '+%I:%M %p') ==="; exit 0; fi

  echo; echo "--- fixit ---"
  FREE_GB=$(df -BG --output=avail "$INCOMING" | tail -n 1 | tr -dc '0-9')
  if [ "${FREE_GB:-0}" -lt 50 ]; then
    echo "Skipped fixit: only ${FREE_GB} GB free on the drive (need 50). Clear some space."
  else
    echo y | python3 "$SCRIPTS/fixit.py" 2>&1 | tr '\r' '\n' | grep -v '^frame=' | grep -v '^\s*$'
  fi

  sleep 180   # sortit skips anything changed in the last 2 minutes
  echo; echo "--- sortit ---"
  if python3 -c "import sys; sys.path.insert(0, '$SCRIPTS'); import sort_incoming as s; sys.exit(0 if len(s.NEVER) > 2 else 1)" 2>/dev/null; then
    echo y | python3 "$SCRIPTS/sort_incoming.py" 2>&1
  else
    echo "Skipped sortit: your private folders aren't on its never-touch list, so I won't run it unattended. Run sortit by hand."
  fi
  echo; echo "=== finished $(date '+%I:%M %p') ==="
} >> "$LOG" 2>&1
