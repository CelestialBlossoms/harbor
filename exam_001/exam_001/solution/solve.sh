#!/bin/bash
set -euo pipefail

LOG_FILE="/data/access.log"
REPORT_FILE="/output/report.txt"

mkdir -p /output

top_ip=$(
    awk '{ count[$1]++ } END { for (ip in count) print count[ip], ip }' "$LOG_FILE" \
        | sort -k1,1nr -k2,2 \
        | head -n 1
)

top_count=$(printf '%s\n' "$top_ip" | awk '{ print $1 }')
top_addr=$(printf '%s\n' "$top_ip" | awk '{ print $2 }')

{
    echo "=== Top IP ==="
    echo "${top_addr}: ${top_count} requests"
    echo
    echo "=== Status Code Distribution ==="
    awk '
        match($0, /" [0-9]{3} /) {
            code = substr($0, RSTART + 2, 3)
            count[code]++
        }
        END {
            for (code in count) {
                print code ": " count[code]
            }
        }
    ' "$LOG_FILE" | sort -n
} > "$REPORT_FILE"
