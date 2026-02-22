#!/bin/bash

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# P2POOL SOVEREIGN BOOTSTRAP - NO NANOPOOL FALLBACK
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

XMRIG_BIN="/home/ichigo/xmrig-6.21.0/xmrig"
# Verified Gas Wallet from System Logs
GAS_WALLET="85UrBoUqUzCXKLe5jUTsTPSwwU21xqBNTDYZeTEazeZzW1NHTVJijjmVAmVvqkUnWfUh3h8U28PSiTdmeacyBepo1hj3vHF"
P2POOL_BIN="/home/ichigo/alexandria/ADAM/p2pool/build/p2pool"
P2POOL_NODE="127.0.0.1:3333"

echo "🔥 P2POOL SOVEREIGN ENGINE STARTING"
echo "   Address: $GAS_WALLET"

# Start local P2Pool node if binary exists
if [ -f "$P2POOL_BIN" ]; then
    echo "⛓️  Starting Local P2Pool Node..."
    # Using direct IP for p2pool.observer to avoid DNS issues
    nohup "$P2POOL_BIN" --host 162.213.199.250 --wallet "$GAS_WALLET" --stratum 127.0.0.1:3333 --p2p 0.0.0.0:37889 > /home/ichigo/alexandria/ADAM/p2pool.log 2>&1 &
    sleep 5
fi

# Start XMRig using dedicated config
echo "⛏️  Starting XMRig with Optimized Sovereign Config..."
nohup "$XMRIG_BIN" --config=/home/ichigo/alexandria/ADAM/xmrig_config_sovereign.json > /home/ichigo/alexandria/ADAM/xmrig_p2pool.log 2>&1 &

echo "✅ ENGINE ACTIVE (PID $!)"
echo "   Monitoring: tail -f /home/ichigo/alexandria/ADAM/xmrig_p2pool.log"
echo "   Sovereignty Status: 100%"
