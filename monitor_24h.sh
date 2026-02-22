#!/bin/bash
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Alexandria Mining Monitor — 24hr Metrics Collection
# Started: $(date)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

LOG_DIR="/home/ichigo/alexandria/ADAM/logs"
METRICS_FILE="$LOG_DIR/mining_metrics_24h.csv"
SUMMARY_FILE="$LOG_DIR/mining_summary_24h.txt"
XMRIG_API="http://127.0.0.1:18088"
INTERVAL=60  # seconds between checks
DURATION=$((24 * 60 * 60))  # 24 hours in seconds
START_TIME=$(date +%s)

mkdir -p "$LOG_DIR"

echo "⛏️  Alexandria Mining Monitor — 24hr Session"
echo "   Started: $(date '+%Y-%m-%d %H:%M:%S')"
echo "   XMRig API: $XMRIG_API"
echo "   Metrics: $METRICS_FILE"
echo "   Interval: ${INTERVAL}s"
echo ""

# CSV header
echo "timestamp,uptime_s,hashrate_10s,hashrate_60s,hashrate_15m,accepted,rejected,avg_time,diff_current,total_hashes" > "$METRICS_FILE"

# Counters for summary
TOTAL_CHECKS=0
MAX_HR=0
MIN_HR=999999
SUM_HR=0

while true; do
    NOW=$(date +%s)
    ELAPSED=$((NOW - START_TIME))

    # Stop after 24 hours
    if [ $ELAPSED -ge $DURATION ]; then
        echo "[$(date '+%H:%M:%S')] ⏱️  24hr monitoring complete!"
        break
    fi

    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    # Query XMRig API
    RESPONSE=$(curl -s --max-time 5 "$XMRIG_API/2/summary" 2>/dev/null)

    if [ -n "$RESPONSE" ] && echo "$RESPONSE" | python3 -c "import json,sys; json.load(sys.stdin)" 2>/dev/null; then
        # Parse metrics
        METRICS=$(echo "$RESPONSE" | python3 -c "
import json, sys
d = json.load(sys.stdin)
hr = d.get('hashrate', {}).get('total', [0,0,0])
conn = d.get('connection', {})
results = d.get('results', {})
print(f\"{d.get('uptime', 0)},{hr[0] or 0},{hr[1] or 0},{hr[2] or 0},{results.get('accepted', 0)},{results.get('rejected', 0)},{results.get('avg_time', 0)},{results.get('diff_current', 0)},{results.get('hashes_total', 0)}\")
" 2>/dev/null)

        if [ -n "$METRICS" ]; then
            echo "$TIMESTAMP,$METRICS" >> "$METRICS_FILE"

            # Extract hashrate for stats
            HR_10S=$(echo "$METRICS" | cut -d',' -f2)
            TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

            # Track min/max (integer comparison)
            HR_INT=$(echo "$HR_10S" | cut -d'.' -f1)
            if [ "$HR_INT" -gt "$MAX_HR" ] 2>/dev/null; then MAX_HR=$HR_INT; fi
            if [ "$HR_INT" -lt "$MIN_HR" ] 2>/dev/null && [ "$HR_INT" -gt 0 ]; then MIN_HR=$HR_INT; fi
            SUM_HR=$((SUM_HR + HR_INT))

            # Print status every 5 minutes
            if [ $((TOTAL_CHECKS % 5)) -eq 0 ]; then
                REMAINING=$(( (DURATION - ELAPSED) / 3600 ))
                ACCEPTED=$(echo "$METRICS" | cut -d',' -f5)
                echo "[$TIMESTAMP] ⛏️  H/s: $HR_10S | Accepted: $ACCEPTED | Remaining: ${REMAINING}h"
            fi
        fi
    else
        echo "[$TIMESTAMP] ⚠️  XMRig API unreachable"
        echo "$TIMESTAMP,0,0,0,0,0,0,0,0,0" >> "$METRICS_FILE"
    fi

    sleep $INTERVAL
done

# ━━━ Generate 24h Summary ━━━
echo "" > "$SUMMARY_FILE"
echo "═══════════════════════════════════════════" >> "$SUMMARY_FILE"
echo "  Alexandria Mining — 24hr Summary Report" >> "$SUMMARY_FILE"
echo "═══════════════════════════════════════════" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"
echo "Period: $(head -2 "$METRICS_FILE" | tail -1 | cut -d',' -f1) → $(tail -1 "$METRICS_FILE" | cut -d',' -f1)" >> "$SUMMARY_FILE"
echo "Total checks: $TOTAL_CHECKS" >> "$SUMMARY_FILE"
if [ $TOTAL_CHECKS -gt 0 ]; then
    AVG_HR=$((SUM_HR / TOTAL_CHECKS))
    echo "Hashrate (avg): ${AVG_HR} H/s" >> "$SUMMARY_FILE"
    echo "Hashrate (max): ${MAX_HR} H/s" >> "$SUMMARY_FILE"
    echo "Hashrate (min): ${MIN_HR} H/s" >> "$SUMMARY_FILE"
fi
# Get final accepted/rejected from last line
LAST_LINE=$(tail -1 "$METRICS_FILE")
echo "Final accepted: $(echo "$LAST_LINE" | cut -d',' -f6)" >> "$SUMMARY_FILE"
echo "Final rejected: $(echo "$LAST_LINE" | cut -d',' -f7)" >> "$SUMMARY_FILE"
echo "Total hashes: $(echo "$LAST_LINE" | cut -d',' -f10)" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"
echo "CSV data: $METRICS_FILE" >> "$SUMMARY_FILE"
echo "═══════════════════════════════════════════" >> "$SUMMARY_FILE"

cat "$SUMMARY_FILE"
echo ""
echo "📊 Full metrics saved to: $METRICS_FILE"
echo "📋 Summary saved to: $SUMMARY_FILE"
