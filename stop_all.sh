#!/bin/bash
# Stop all VNC services

echo "Stopping x11vnc..."
pkill -x x11vnc 2>/dev/null && echo "x11vnc stopped" || echo "x11vnc not running"

echo "Stopping websockify/noVNC..."
pkill -f websockify 2>/dev/null && echo "websockify stopped" || echo "websockify not running"

echo ""
echo "All VNC services stopped."
