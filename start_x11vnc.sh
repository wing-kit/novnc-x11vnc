#!/bin/bash
# Start x11vnc VNC server
# This script waits for X server to be ready before starting

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Detect display
DISPLAY_NUM=${DISPLAY:-:0}
export DISPLAY=$DISPLAY_NUM

# Check if password file exists
if [ ! -f ~/.vnc/passwd ]; then
    echo "ERROR: Password file not found!"
    echo "Please run install.sh first or create password with:"
    echo "  x11vnc -storepasswd"
    exit 1
fi

# Wait for X server to be ready (for boot/cron startup)
echo "Waiting for X server..."
MAX_WAIT=60
WAITED=0
while [ $WAITED -lt $MAX_WAIT ]; do
    if pgrep -f "Xorg" > /dev/null 2>&1; then
        echo "X server is running"
        break
    fi
    sleep 2
    WAITED=$((WAITED + 2))
    echo "Waiting... ($WAITED seconds)"
done

if [ $WAITED -ge $MAX_WAIT ]; then
    echo "Timeout waiting for X server"
    exit 1
fi

# Wait for X authority file
echo "Waiting for X authority file..."
WAITED=0
while [ $WAITED -lt $MAX_WAIT ]; do
    if [ -f "/run/user/$(id -u)/gdm/Xauthority" ] || [ -f ~/.Xauthority ]; then
        echo "X authority file found"
        break
    fi
    sleep 2
    WAITED=$((WAITED + 2))
done

# Allow local connections to X server
xhost +local: > /dev/null 2>&1 || true

# Find X authority file (try common locations)
X_AUTH=""
if [ -f "/run/user/$(id -u)/gdm/Xauthority" ]; then
    X_AUTH="/run/user/$(id -u)/gdm/Xauthority"
elif [ -f ~/.Xauthority ]; then
    X_AUTH=~/.Xauthority
fi

# Kill existing x11vnc if running
pkill -x x11vnc 2>/dev/null || true
sleep 1

# Start x11vnc
echo "Starting x11vnc on display $DISPLAY_NUM..."
if [ -n "$X_AUTH" ]; then
    echo "Using X authority file: $X_AUTH"
    x11vnc \
        -display $DISPLAY_NUM \
        -auth "$X_AUTH" \
        -forever \
        -noxdamage \
        -repeat \
        -rfbauth ~/.vnc/passwd \
        -rfbport 5900 \
        -shared \
        -bg \
        -o ~/.vnc/x11vnc.log
else
    echo "Trying with -auth guess..."
    x11vnc \
        -display $DISPLAY_NUM \
        -auth guess \
        -forever \
        -noxdamage \
        -repeat \
        -rfbauth ~/.vnc/passwd \
        -rfbport 5900 \
        -shared \
        -bg \
        -o ~/.vnc/x11vnc.log
fi

sleep 2

# Verify x11vnc started
if pgrep -x x11vnc > /dev/null; then
    IP_ADDRESS=$(hostname -I | awk '{print $1}')
    echo ""
    echo "✅ x11vnc started successfully!"
    echo "Check log: tail -f ~/.vnc/x11vnc.log"
    echo "Connect using VNC client to: $IP_ADDRESS:5900"
else
    echo "❌ Failed to start x11vnc. Check log: ~/.vnc/x11vnc.log"
    exit 1
fi
