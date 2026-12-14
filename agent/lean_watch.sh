#!/bin/bash
# Lean build watcher. Run on the machine that has Lean, from anywhere:
#   bash <project>/agent/lean_watch.sh      (leave it running; Ctrl-C to stop)
# On any change to a .lean file in <project>/formal (or a file named .rebuild there):
#   runs `lake build`, streaming output into formal/build.log; if the build succeeds and
#   Audit.lean exists, runs `lake env lean Audit.lean` (the axiom report) into the same log.
# The last line of build.log is "=== finished ..." when a run is complete.

cd "$(dirname "$0")/../formal" || { echo "no formal/ folder next to agent/"; exit 1; }
mkdir -p .lake
stamp=.lake/.watch_stamp
next=.lake/.watch_next
[ -f "$stamp" ] || touch -t 197001010000 "$stamp"
echo "watching $(pwd) (Ctrl-C to stop)"
while true; do
  touch "$next"                      # mark the scan time BEFORE scanning: no missed edits
  changed=$(find . -path ./.lake -prune -o -name '*.lean' -newer "$stamp" -print 2>/dev/null | head -1)
  if [ -n "$changed" ] || [ -f .rebuild ]; then
    mv "$next" "$stamp"
    rm -f .rebuild
    echo "=== build started $(date '+%Y-%m-%d %H:%M:%S')" > build.log
    lake build >> build.log 2>&1
    code=$?
    echo "=== lake build exit=$code" >> build.log
    if [ $code -eq 0 ] && [ -f Audit.lean ]; then
      echo "=== audit" >> build.log
      lake env lean Audit.lean >> build.log 2>&1
      echo "=== audit exit=$?" >> build.log
    fi
    echo "=== finished $(date '+%Y-%m-%d %H:%M:%S')" >> build.log
    echo "built at $(date '+%H:%M:%S'): exit=$code"
  fi
  sleep 1
done
