# Changelog

## [1.0.0] - 2026-12-16
First public release, generalised from the script that keeps a home lab's NFS clients healthy after NAS updates.
- Acts only on `Stale file handle`, after a second check 30 s later; slow, hung or unreachable mounts are logged and left alone.
- Checks the NFS server answers before remounting; re-activates Proxmox VE storages with `pvesm`.
- Restarts systemd units or Docker containers (`docker:<name>`) listed for each mount.
- `/etc/nfs-heal.conf`, systemd timer every 5 minutes, install and uninstall scripts.
- ShellCheck and a smoke test in CI.
