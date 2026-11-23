#!/usr/bin/env bash
# Auto-start Tailscale inside this Codespace (userspace networking mode).
# Invoked on every Codespace start via postStartCommand in devcontainer.json.
# - Installs Tailscale if the binary is missing (e.g. after a full rebuild).
# - Starts the daemon only if it is not already running (idempotent).
# - Login state persists in /var/lib/tailscale across stop/start, so after the
#   first interactive login the daemon reconnects on its own. After a full
#   rebuild the state is wiped: run once, interactively:
#     sudo tailscale up --ssh --hostname codespace-shiny-robot
set -u
LOG=/tmp/tailscale-autostart.log
exec >>"$LOG" 2>&1
echo "=== $(date -Is) start-tailscale ==="
if ! command -v tailscale >/dev/null 2>&1; then
  echo "tailscale not installed; installing..."
  curl -fsSL https://tailscale.com/install.sh | sh
fi
if pgrep -x tailscaled >/dev/null 2>&1; then
  echo "tailscaled already running"
else
  echo "starting tailscaled (userspace networking)..."
  sudo nohup tailscaled --tun=userspace-networking --socks5-server=localhost:1055 >/tmp/tailscaled.log 2>&1 &
  sleep 5
fi
tailscale status || echo "tailscale not logged in yet (see header comment)"
