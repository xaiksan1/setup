#!/bin/bash

echo "📊 P2POOL MONITORING"
echo "===================="
echo ""

while true; do
    echo "[$(date '+%Y-%m-%d %H:%M:%S')]"

    # Check P2Pool status
    curl -s http://127.0.0.1:3334/api/network 2>/dev/null | jq '.difficulty, .hashrate' || echo "P2Pool: Initializing..."

    # Check XMRig status
    curl -s http://127.0.0.1:18088/api/v1/summary 2>/dev/null | jq '.hashrate' || echo "XMRig: Initializing..."

    echo ""
    sleep 30
done
