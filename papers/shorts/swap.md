# Swap and sleep changes: MacBook A1398, Debian Trixie, ZFS root (ZFSBootMenu)

## Decisions
- **Hibernation: skipped.** Resume from a zvol is unsupported by OpenZFS and risks pool corruption.
- **Sleep:** `/sys/power/mem_sleep` shows `s2idle [deep]`, so S3 suspend-to-RAM is already active and no kernel parameter is needed.

## Changes made
| Area | Change |
|---|---|
| `vm.swappiness` | Set to `10` via `/etc/sysctl.d/99-swappiness.conf` |
| Swap zvol | Destroyed and recreated as `rpool/ROOT/debian/swap` |
| Swap formatting | `mkswap` with label `swap`, new UUID `ec2721c4-2fd1-4b1a-9919-e684bbf435ed` |
| `/etc/fstab` | `UUID=ec2721c4-2fd1-4b1a-9919-e684bbf435ed none swap defaults 0 0` |

## New zvol properties
| Property | Old | New |
|---|---|---|
| size | 24G | 24G |
| volblocksize | 16K | 4K |
| compression | off | zle |
| sync | always | always |
| logbias | latency | throughput |
| primarycache | all | metadata |
| secondarycache | all | none |
| com.sun:auto-snapshot | (unset) | false |

Note: ZFS warned that 4K is below the default minimum block size (16K). This is only a warning, and 4K is kept on purpose because it matches the page size. Encryption is inherited from the parent dataset.

## Checks done
- `swapon --show`: `/dev/zd0`, 24G, 0B used, priority -2.
- `blkid`: `TYPE="swap"` with the new UUID.
- No `resume` config in `/etc/initramfs-tools/`.
- No `/etc/default/grub` (ZFSBootMenu is used instead of GRUB).
- ZBM command line (`org.zfsbootmenu:commandline`) is `quiet`, with no `resume=`.

## Still to verify after reboots