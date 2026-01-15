#!/bin/bash
# Start noVNC web interface for browser access

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NOVNC_DIR="$HOME/noVNC"
VNC_PORT=5900
NOVNC_PORT=6080

# Check if noVNC is installed
if [ ! -d "$NOVNC_DIR" ]; then
    echo "noVNC not found. Please run install.sh first."
    exit 1
fi

# Check if x11vnc is running
if ! pgrep -x x11vnc > /dev/null; then
    echo "x11vnc is not running. Starting it..."
    "$SCRIPT_DIR/start_x11vnc.sh"
    sleep 2
fi

# Start websockify
echo "Starting websockify on port $NOVNC_PORT..."

# Kill existing websockify if running
pkill -9 -f "websockify.*$NOVNC_PORT" 2>/dev/null || true
sleep 1

# Start websockify in background (listen on all interfaces: 0.0.0.0)
cd "$NOVNC_DIR/utils/websockify"
nohup ./run --web "$NOVNC_DIR" 0.0.0.0:$NOVNC_PORT localhost:$VNC_PORT > ~/.vnc/novnc.log 2>&1 &

sleep 2

# Check if websockify started successfully
if pgrep -f "websockify.*$NOVNC_PORT" > /dev/null; then
    IP_ADDRESS=$(hostname -I | awk '{print $1}')
    echo ""
    echo "✅ noVNC started successfully!"
    echo "Access your desktop via browser at:"
    echo "  http://$IP_ADDRESS:$NOVNC_PORT/vnc.html"
    echo "  or"
    echo "  http://$IP_ADDRESS:$NOVNC_PORT/vnc_lite.html"
    echo ""
    echo "Log file: ~/.vnc/novnc.log"
else
    echo "❌ Failed to start websockify. Check log: ~/.vnc/novnc.log"
    exit 1
fi
