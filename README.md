# x11vnc + noVNC Setup

Complete setup for remote desktop access via VNC and web browser using x11vnc and noVNC.

## Features

- ✅ VNC server (x11vnc) for traditional VNC clients
- ✅ Web-based VNC client (noVNC) accessible via browser
- ✅ Automatic X server detection and waiting
- ✅ Cron-based autostart after reboot
- ✅ Easy-to-use management scripts

## Quick Start

### 1. Install

```bash
./install.sh
```

This will:
- Install x11vnc and dependencies
- Prompt you to set VNC password
- Clone noVNC repository
- Set up autostart

### 2. Start Services

Services start automatically after reboot. To start manually:

```bash
./start_x11vnc.sh    # Start VNC server
./start_novnc.sh     # Start web interface
```

### 3. Access Your Desktop

**Via Web Browser (noVNC):**
```
http://<your-ip>:6080/vnc.html
```

**Via VNC Client:**
```
<your-ip>:5900
```

Find your IP address:
```bash
hostname -I
```

## Scripts

| Script | Description |
|--------|-------------|
| `install.sh` | Complete installation (packages + noVNC + autostart) |
| `start_x11vnc.sh` | Start x11vnc VNC server |
| `start_novnc.sh` | Start noVNC web interface |
| `stop_all.sh` | Stop all VNC services |
| `status.sh` | Check status of all services |
| `setup_autostart.sh` | Configure cron autostart |
| `remove_autostart.sh` | Remove cron autostart |

## Configuration

### Ports

- **VNC Server**: 5900 (x11vnc)
- **Web Interface**: 6080 (noVNC/websockify)

### Password

Change VNC password:
```bash
x11vnc -storepasswd
```

Password is stored in `~/.vnc/passwd`

### Autostart

Services are configured to start automatically after reboot using cron:

```bash
# View autostart configuration
crontab -l

# Reconfigure autostart
./setup_autostart.sh

# Remove autostart
./remove_autostart.sh
```

## Logs

```bash
# VNC server log
tail -f ~/.vnc/x11vnc.log

# noVNC log
tail -f ~/.vnc/novnc.log

# Autostart logs
tail -f ~/.vnc/x11vnc_cron.log
tail -f ~/.vnc/novnc_cron.log
```

## Troubleshooting

### Services not starting

1. Check status:
   ```bash
   ./status.sh
   ```

2. Check logs:
   ```bash
   tail ~/.vnc/x11vnc.log
   tail ~/.vnc/novnc.log
   ```

3. Start manually:
   ```bash
   ./start_x11vnc.sh
   ./start_novnc.sh
   ```

### Connection refused

1. Check if services are running:
   ```bash
   pgrep x11vnc
   pgrep -f websockify
   ```

2. Check firewall:
   ```bash
   sudo ufw allow 5900/tcp
   sudo ufw allow 6080/tcp
   ```

### X server issues

1. Allow X connections:
   ```bash
   export DISPLAY=:0
   xhost +local:
   ```

2. Check X authority file:
   ```bash
   ls -la /run/user/$(id -u)/gdm/Xauthority
   ls -la ~/.Xauthority
   ```

## Requirements

- Ubuntu/Debian Linux with X11 (not Wayland)
- Python 3
- Git
- sudo access for installation

## Security Notes

- VNC password is stored in `~/.vnc/passwd`
- Services listen on all interfaces by default
- Consider using SSH tunnel for secure remote access:
  ```bash
  ssh -L 6080:localhost:6080 user@remote-host
  ```

## License

MIT License - Feel free to use and modify.
