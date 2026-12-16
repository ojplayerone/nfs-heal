#!/bin/bash
# Install or update nfs-heal (run as root from a clone of the repo).
set -euo pipefail
cd "$(dirname "$0")"
[ "$(id -u)" -eq 0 ] || { echo "run as root (sudo ./install.sh)"; exit 1; }
install -m 0755 nfs-heal /usr/local/sbin/nfs-heal
install -m 0644 systemd/nfs-heal.service systemd/nfs-heal.timer /etc/systemd/system/
if [ ! -e /etc/nfs-heal.conf ]; then
  install -m 0644 nfs-heal.conf.example /etc/nfs-heal.conf
  echo "Created /etc/nfs-heal.conf: add your NFS mounts, then run: systemctl enable --now nfs-heal.timer"
else
  echo "Kept your /etc/nfs-heal.conf"
fi
systemctl daemon-reload
echo "Installed $(/usr/local/sbin/nfs-heal --version). Test a mount: nfs-heal /your/mountpoint"
