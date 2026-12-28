#!/bin/bash
# Simple log analyzer: flags IPs with many 404s or 401s

LOG="${1:-access.log}"
THRESHOLD=3

if [ ! -f "$LOG" ]; then
  echo "Error: file '$LOG' not found"
  exit 1
fi

echo "Analyzing $LOG ($(wc -l < "$LOG") requests)"
echo

echo "== Possible scanning: IPs with $THRESHOLD+ 404 errors =="
awk -v t="$THRESHOLD" '$8==404 {c[$1]++} END {for (ip in c) if (c[ip]>=t) print c[ip], ip}' "$LOG" | sort -rn
echo

echo "== Possible password guessing: IPs with $THRESHOLD+ 401 errors =="
awk -v t="$THRESHOLD" '$8==401 {c[$1]++} END {for (ip in c) if (c[ip]>=t) print c[ip], ip}' "$LOG" | sort -rn
echo

echo "== Top 5 busiest IPs =="
cut -d' ' -f1 "$LOG" | sort | uniq -c | sort -rn | head -n 5
