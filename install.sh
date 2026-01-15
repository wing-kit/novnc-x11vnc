#!/bin/bash
# Complete installation script for x11vnc + noVNC
# This script installs all dependencies and sets up the VNC server

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=========================================="
echo "x11vnc + noVNC Installation Script"
echo "=========================================="
echo ""

# Step 1: Install packages
echo "Step 1: Installing system packages..."
sudo apt-get update
sudo apt-get install -y x11vnc python3-websockify git

echo ""
echo "Step 2: Setting up VNC password..."
mkdir -p ~/.vnc
if [ ! -f ~/.vnc/passwd ]; then
    x11vnc -storepasswd
    echo "Password stored in ~/.vnc/passwd"
else
    echo "Password file already exists at ~/.vnc/passwd"
fi

echo ""
echo "Step 3: Installing noVNC..."
NOVNC_DIR="$HOME/noVNC"
if [ ! -d "$NOVNC_DIR" ]; then
    cd ~
    git clone https://github.com/novnc/noVNC.git
    cd noVNC
    git clone https://github.com/novnc/websockify.git utils/websockify
    echo "noVNC installed in $NOVNC_DIR"
else
    echo "noVNC already exists in $NOVNC_DIR"
fi

cd "$SCRIPT_DIR"

echo ""
echo "Step 4: Setting up autostart..."
./setup_autostart.sh

echo ""
echo "=========================================="
echo "Installation Complete!"
echo "=========================================="
echo ""
echo "To start services manually:"
echo "  ./start_x11vnc.sh"
echo "  ./start_novnc.sh"
echo ""
echo "Services will start automatically after reboot."
echo ""
IP=$(hostname -I | awk '{print $1}')
echo "Access your desktop:"
echo "  Web: http://$IP:6080/vnc.html"
echo "  VNC: $IP:5900"
echo ""
