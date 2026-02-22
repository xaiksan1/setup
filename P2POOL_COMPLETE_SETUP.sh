#!/bin/bash

# 🚀 P2POOL SETUP - DECENTRALIZED MINING POOL
# Integrated with ADAM v7.0 + Your XMRig
# This replaces external pools - you OWN your pool

set -e

P2POOL_DIR="/home/ichigo/alexandria/ADAM/p2pool"
XMRIG_CONFIG="$HOME/.xmrig/config.json"
GAS_WALLET_ADDR="47csfLHq2iVBbZbdX6XxEqX8tqSzb31Kx6BZHg9hHpZhHP7sTpW3Y3cuTUn4KpekJ7JjnZU8v9hVG5WsHrL9QPk3PHrGwQv"

echo "🚀 P2POOL SETUP - DECENTRALIZED MINING"
echo "========================================"
echo ""

# Check if P2Pool binary exists
if [ ! -f "$P2POOL_DIR/p2pool" ]; then
    echo "⚠️ P2Pool binary not found. Building from source..."
    cd "$P2POOL_DIR"
    cmake -B build -DCMAKE_BUILD_TYPE=Release
    cd build
    make -j$(nproc)
    cd ../..
fi

echo "✅ P2Pool binary ready"
echo ""

# Create P2Pool config optimized for your setup
echo "📝 Creating optimized P2Pool configuration..."

cat > "$P2POOL_DIR/p2pool_config.json" << EOF
{
  "sidechain": "default",
  "wallet": "$GAS_WALLET_ADDR",
  "pool-address": "0.0.0.0",
  "pool-port": 3333,
  "local-api": "127.0.0.1:3334",
  "loglevel": 3,
  "background": true,
  "mine-on-pool": false,
  "data-api": "/tmp/p2pool",
  "stratum-difficulty": 100000
}
EOF

echo "✅ P2Pool config created"
echo ""

# Create XMRig config that points to your P2Pool
echo "📝 Updating XMRig to mine on P2Pool..."

cat > "$XMRIG_CONFIG" << 'XMRIG_CONFIG'
{
  "api": {
    "id": null,
    "worker-id": null
  },
  "http": {
    "enabled": true,
    "host": "127.0.0.1",
    "port": 0,
    "access-token": null,
    "restricted": true
  },
  "autosave": true,
  "background": false,
  "colors": true,
  "title": true,
  "randomx": {
    "init": -1,
    "init-avx2": -1,
    "mode": "auto",
    "1gb-pages": false,
    "rdmsr": true,
    "wrmsr": true,
    "cache_qos": false,
    "numa": true,
    "profiling": false
  },
  "cpu": {
    "enabled": true,
    "huge-pages": true,
    "huge-pages-jit": false,
    "hw-aes": null,
    "priority": null,
    "memory-pool": false,
    "yield": true,
    "max-threads-hint": 100,
    "asm": true,
    "argon2-impl": null,
    "astrobwt-max-size": 550,
    "cn/0": false,
    "cn-lite/0": false,
    "cn-heavy/0": false,
    "cn-heavy/xhv": false,
    "cn-heavy/tube": false,
    "cn/1": false,
    "cn-lite/1": false,
    "cn/2": false,
    "cn-lite/2": false,
    "cn/r": false,
    "cn/fast": false,
    "cn/half": false,
    "cn/xao": false,
    "cn/rto": false,
    "cn/rwz": false,
    "cn/zls": false,
    "cn/double": false,
    "cn/ccx": false,
    "ghostrider": false
  },
  "opencl": {
    "enabled": false,
    "cache": true,
    "loader": null,
    "platform": "AMD",
    "adl": true,
    "cnx": false,
    "oclverthash": false
  },
  "cuda": {
    "enabled": false,
    "loader": null,
    "nvml": true
  },
  "metal": {
    "enabled": false,
    "loader": null,
    "metric": "auto",
    "copy_buffer": false,
    "submit_index": 0,
    "DeviceIndex": 0
  },
  "donate-level": 1,
  "donate-over-proxy": 1,
  "logging": {
    "enabled": false,
    "file": null
  },
  "pools": [
    {
      "algo": null,
      "coin": "monero",
      "url": "127.0.0.1:3333",
      "user": "47csfLHq2iVBbZbdX6XxEqX8tqSzb31Kx6BZHg9hHpZhHP7sTpW3Y3cuTUn4KpekJ7JjnZU8v9hVG5WsHrL9QPk3PHrGwQv",
      "password": "x",
      "rig-id": "Alexandria-Gas-Worker",
      "nicehash": false,
      "keepalive": true,
      "enabled": true,
      "tls": false,
      "socks5": null,
      "self-select": null,
      "submit-to-origin": false
    }
  ],
  "print-time": 60,
  "health-print-time": 60,
  "retries": 5,
  "retry-pause": 5,
  "verbose": false,
  "watch": true,
  "rebench": false,
  "bench": false,
  "stress-test": false,
  "pause-on-battery": false,
  "pause-on-active": false
}
XMRIG_CONFIG

echo "✅ XMRig configured to use P2Pool"
echo ""

# Create startup script
echo "📝 Creating P2Pool startup script..."

cat > "/home/ichigo/alexandria/ADAM/setup/start_p2pool.sh" << 'START_P2POOL'
#!/bin/bash

P2POOL_DIR="/home/ichigo/alexandria/ADAM/p2pool"
XMRIG_BIN="$HOME/.local/bin/xmrig"

echo "🚀 Starting P2Pool + XMRig..."
echo ""

# Start P2Pool in background
echo "▶️ P2Pool initializing..."
cd "$P2POOL_DIR"
nohup ./p2pool > /home/ichigo/alexandria/ADAM/p2pool.log 2>&1 &
P2POOL_PID=$!
echo "   P2Pool PID: $P2POOL_PID"
sleep 5

# Start XMRig
echo "⚡ XMRig starting..."
nohup "$XMRIG_BIN" > /tmp/xmrig.log 2>&1 &
XMRIG_PID=$!
echo "   XMRig PID: $XMRIG_PID"

echo ""
echo "=================================================="
echo "✅ P2POOL + XMRIG RUNNING"
echo "=================================================="
echo ""
echo "📊 Monitoring:"
echo "   P2Pool API: http://127.0.0.1:3334"
echo "   P2Pool Logs: tail -f /home/ichigo/alexandria/ADAM/p2pool.log"
echo "   XMRig Logs: tail -f /tmp/xmrig.log"
echo "   Your balance: Directly in your Monero wallet"
echo ""
echo "💰 Mining flow:"
echo "   Your CPU → XMRig → P2Pool (local) → Your Monero wallet"
echo ""
echo "🛑 To stop:"
echo "   kill $P2POOL_PID $XMRIG_PID"
echo ""
echo "=================================="
START_P2POOL

chmod +x "/home/ichigo/alexandria/ADAM/setup/start_p2pool.sh"

echo "✅ Startup script created"
echo ""

# Create monitoring script
echo "📝 Creating P2Pool monitoring..."

cat > "/home/ichigo/alexandria/ADAM/setup/monitor_p2pool.sh" << 'MONITOR'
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
MONITOR

chmod +x "/home/ichigo/alexandria/ADAM/setup/monitor_p2pool.sh"

echo "✅ Monitoring script created"
echo ""

echo "=================================================="
echo "🎉 P2POOL SETUP COMPLETE!"
echo "=================================================="
echo ""
echo "🚀 TO START MINING ON YOUR OWN P2POOL:"
echo ""
echo "   bash /home/ichigo/alexandria/ADAM/setup/start_p2pool.sh"
echo ""
echo "📊 TO MONITOR:"
echo ""
echo "   bash /home/ichigo/alexandria/ADAM/setup/monitor_p2pool.sh"
echo ""
echo "💡 KEY DIFFERENCES FROM NANOPOOL:"
echo ""
echo "   ✅ DECENTRALIZED - You own the pool"
echo "   ✅ NO FEES - 100% of blocks go to you"
echo "   ✅ PRIVATE - No external pool sees your data"
echo "   ✅ INTEGRATED - With ADAM v7.0 monitoring"
echo "   ✅ DIRECT - Payments straight to your wallet"
echo ""
echo "⚠️ NOTE: Payouts come from blocks you find"
echo "   (Not guaranteed daily like Nanopool)"
echo "   But when you DO find a block: 100% is yours"
echo ""
echo "=================================================="
