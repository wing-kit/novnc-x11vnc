#!/bin/bash
# Setup autostart using cron @reboot
# This runs the VNC services automatically after system boot

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Setting up autostart using cron..."

# Create new crontab entries
CRON_ENTRIES="@reboot sleep 10 && $SCRIPT_DIR/start_x11vnc.sh >> ~/.vnc/x11vnc_cron.log 2>&1
@reboot sleep 15 && $SCRIPT_DIR/start_novnc.sh >> ~/.vnc/novnc_cron.log 2>&1"

# Get existing crontab (excluding our entries)
EXISTING_CRON=$(crontab -l 2>/dev/null | grep -v "start_x11vnc.sh\|start_novnc.sh" || true)

# Combine existing and new entries
if [ -n "$EXISTING_CRON" ]; then
    echo "$EXISTING_CRON
$CRON_ENTRIES" | crontab -
else
    echo "$CRON_ENTRIES" | crontab -
fi

echo ""
echo "✅ Cron autostart configured!"
echo ""
echo "Current cron jobs:"
crontab -l
echo ""
echo "Services will start automatically after reboot."
echo ""
echo "To remove autostart:"
echo "  ./remove_autostart.sh"
