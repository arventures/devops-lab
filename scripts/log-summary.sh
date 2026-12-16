#!/usr/bin/env bash
# Summarise a web server access log: requests, server errors, and requests per status code.
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: log-summary.sh LOGFILE" >&2
  exit 2
fi
log=$1
if [ ! -f "$log" ]; then
  echo "log-summary.sh: no such file: $log" >&2
  exit 1
fi

echo "Requests: $(awk 'END { print NR }' "$log")"
echo "Server errors: $(awk '$9 >= 500 { n++ } END { print n + 0 }' "$log")"
awk '{ print $9 }' "$log" | sort | uniq -c | sort -k1,1nr -k2,2n | awk '{ print $2, $1 }'
