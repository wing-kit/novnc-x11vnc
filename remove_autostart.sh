#!/bin/bash
# Remove autostart cron entries

echo "Removing autostart cron entries..."

# Get existing crontab, remove our entries
crontab -l 2>/dev/null | grep -v "start_x11vnc.sh\|start_novnc.sh" | crontab - 2>/dev/null || crontab -r 2>/dev/null || true

echo ""
echo "✅ Autostart removed!"
echo ""
echo "Current cron jobs:"
crontab -l 2>/dev/null || echo "(no cron jobs)"
