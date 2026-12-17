# nfs-heal

[![CI](https://github.com/ojplayerone/nfs-heal/actions/workflows/ci.yml/badge.svg)](https://github.com/ojplayerone/nfs-heal/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Bash](https://img.shields.io/badge/bash-systemd-4EAA25?logo=gnubash&logoColor=white)

**Self-healing for NFS mounts that go stale.** When a NAS is updated or rebooted, every client can be left with `Stale file handle` on its NFS mounts. Nothing crashes. Backups and apps just quietly fail until someone remounts or reboots. `nfs-heal` notices that, remounts the share, and restarts whatever depends on it, usually within 5 minutes.

Born in a home lab: after a NAS firmware update, every nightly Proxmox Backup Server job failed with `ESTALE` for two nights, and rebooting the Proxmox nodes didn't help (the backup VM was live-migrated, not restarted). Write-up: [My backups failed quietly. Now they heal](https://ondrejgomola.com/lab-notes/).

## What it does (and deliberately doesn't)

Every 5 minutes, for each mount in `/etc/nfs-heal.conf`:

1. `ls` the mount with a 20-second timeout. Healthy → exit silently.
2. Failed → wait 30 s and **check again** (never act on one answer).
3. Act **only** on `Stale file handle`. A slow, hung or unreachable mount (NAS busy, rebooting, network down) is logged and **left alone**, so a running backup is never interrupted.
4. Check that the NFS server answers on TCP 2049. No answer → leave it alone (NAS still rebooting).
5. Lazy-unmount and mount again (Proxmox VE storages are re-activated with `pvesm`), verify, then restart the systemd units or Docker containers listed for that mount.

Everything goes to the journal: `journalctl -t nfs-heal`. An empty log means it has never needed to act.

## Install

Debian / Ubuntu / Proxmox VE / Proxmox Backup Server (anything with systemd and bash):

```bash
git clone https://github.com/ojplayerone/nfs-heal.git
cd nfs-heal
sudo ./install.sh
sudoedit /etc/nfs-heal.conf          # add your mounts (examples inside)
sudo nfs-heal --config               # one manual run; silent when all is well
sudo systemctl enable --now nfs-heal.timer
```

## Configure

`/etc/nfs-heal.conf`: one mount per line, followed by what to restart after a heal:

```
# <mountpoint> [systemd-unit ...] [docker:<container> ...]
/mnt/nas-pbs        proxmox-backup-proxy.service
/mnt/pve/nas-backups
/mnt/photos         docker:immich_server docker:immich_machine_learning
/mnt/media          docker:jellyfin
```

Optional environment overrides (e.g. with `systemctl edit nfs-heal.service`):

| Variable | Default | Meaning |
|---|---|---|
| `NFS_HEAL_SERVER` | from the mount source | NFS server to check before remounting |
| `NFS_HEAL_PORT` | `2049` | NFS port |
| `NFS_HEAL_RECHECK` | `30` | seconds between the two checks |

You can also check a single mount: `nfs-heal /mnt/media docker:jellyfin`.

## Tips

- Mount with `nofail,_netdev` in `/etc/fstab` so a host still boots when the NAS is down. With `x-systemd.automount`, the remount happens on the next access by itself.
- After a NAS update, glance at `journalctl -t nfs-heal --since today`: expect one "healed" line per client.
- Test the heal path safely by restarting the NFS server on the NAS (or exporting the share again), not by unplugging cables: an unreachable NAS is deliberately left alone.

## Uninstall

```bash
sudo ./uninstall.sh            # keeps /etc/nfs-heal.conf
sudo ./uninstall.sh --purge    # removes it too
```

## License

[MIT](LICENSE)
