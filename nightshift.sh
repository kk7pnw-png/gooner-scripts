#!/usr/bin/env bash
# nightshift: the overnight helper for Gooner. Made by Hark for Todd, Dec 2026.
# Cron runs it at midnight. If Incoming is empty it does nothing.
# Otherwise: fixit converts TV-unfriendly movies (no new ones started after 7 AM),
# then sortit moves movies and music into the libraries. Jellyfin scans on its own at 6:30 AM.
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
  if [ -z "$(ls -A "$INCOMING" 2>/dev/null | grep -v '^\.')" ]; then echo "Incoming is empty. Nothing to do. Good night."; exit 0; fi
  if pgrep -f "fixit.py|sort_incoming.py" >/dev/null; then echo "fixit or sortit is already running by hand. Skipping tonight."; exit 0; fi

  echo; echo "--- fixit ---"
  echo y | python3 "$SCRIPTS/fixit.py" 2>&1 | tr '\r' '\n' | grep -v '^frame=' | grep -v '^\s*$'

  sleep 180   # sortit skips anything changed in the last 2 minutes
  echo; echo "--- sortit ---"
  if python3 -c "import sys; sys.path.insert(0, '$SCRIPTS'); import sort_incoming as s; sys.exit(0 if len(s.NEVER) > 2 else 1)" 2>/dev/null; then
    echo y | python3 "$SCRIPTS/sort_incoming.py" 2>&1
  else
    echo "Skipped sortit: your private folders aren't on its never-touch list, so I won't run it unattended. Run sortit by hand."
  fi
  echo; echo "=== finished $(date '+%I:%M %p') ==="
} >> "$LOG" 2>&1
