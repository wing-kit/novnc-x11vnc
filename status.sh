#!/bin/bash
# Check status of VNC services

echo "=== VNC Services Status ==="
echo ""

# Check x11vnc
if pgrep -x x11vnc > /dev/null; then
    echo "x11vnc:     ✅ RUNNING (PID: $(pgrep -x x11vnc))"
else
    echo "x11vnc:     ❌ STOPPED"
fi

# Check websockify
if pgrep -f websockify > /dev/null; then
    echo "websockify: ✅ RUNNING (PID: $(pgrep -f websockify | head -1))"
else
    echo "websockify: ❌ STOPPED"
fi

echo ""

# Get IP address
IP_ADDRESS=$(hostname -I | awk '{print $1}')

echo "=== Access URLs ==="
echo ""
echo "Web (noVNC): http://$IP_ADDRESS:6080/vnc.html"
echo "VNC Client:  $IP_ADDRESS:5900"
echo ""

# Check if accessible
if curl -s -o /dev/null -w "%{http_code}" http://localhost:6080/vnc.html 2>/dev/null | grep -q "200"; then
    echo "Web interface: ✅ ACCESSIBLE"
else
    echo "Web interface: ❌ NOT ACCESSIBLE"
fi

echo ""
echo "=== Autostart Status ==="
if crontab -l 2>/dev/null | grep -q "start_x11vnc.sh"; then
    echo "Autostart:  ✅ ENABLED (cron)"
else
    echo "Autostart:  ❌ DISABLED"
fi
echo ""
