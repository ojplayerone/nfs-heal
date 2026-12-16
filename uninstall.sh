#!/bin/bash
# Remove nfs-heal (keeps /etc/nfs-heal.conf unless you pass --purge).
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "run as root (sudo ./uninstall.sh)"; exit 1; }
systemctl disable --now nfs-heal.timer 2>/dev/null || true
rm -f /usr/local/sbin/nfs-heal /etc/systemd/system/nfs-heal.service /etc/systemd/system/nfs-heal.timer
[ "${1:-}" = "--purge" ] && rm -f /etc/nfs-heal.conf
systemctl daemon-reload
echo "nfs-heal removed."
