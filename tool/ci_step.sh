#!/bin/bash
# Runs a command; when it fails, the end of its output becomes the message
# that GitHub shows for the run, without opening the log.
log=$(mktemp)
"$@" 2>&1 | tee "$log"
code=${PIPESTATUS[0]}
if [ "$code" != 0 ]; then
  echo "::error title=$1 $2 failed ($code)::$(tail -c 3500 "$log" | tr -d '\r' | sed 's/%/%25/g' | awk '{printf "%s%%0A", $0}')"
fi
exit "$code"
