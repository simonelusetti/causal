#!/bin/bash
# Wait until formal/build.log reports a finished run newer than a reference file
# (default: the newest .lean file), polling every 2 s, at most $2 seconds (default 110).
cd "$(dirname "$0")/../formal" || exit 1
ref=${1:-$(ls -t $(find . -path ./.lake -prune -o -name '*.lean' -print) | head -1)}
limit=${2:-110}
for ((i=0; i<limit; i+=2)); do
  if [ build.log -nt "$ref" ] && tail -1 build.log | grep -q '^=== finished'; then
    grep -v 'module system\|^$\|^trace:' build.log; exit 0
  fi
  sleep 2
done
echo "(still building after ${limit}s)"; tail -5 build.log
