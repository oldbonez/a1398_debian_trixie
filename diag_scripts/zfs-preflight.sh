#!/bin/bash

sudo -i
PATH=$PATH:/sbin/

LOG=/tmp/macbook-debian-preflight.txt

{
    echo "=== DATE ==="
    date -Is

    echo "=== SYSTEM ==="
    uname -a
    cat /etc/os-release

    echo "=== UEFI ==="
    test -d /sys/firmware/efi && echo "Booted in UEFI mode"
    efibootmgr -v

    echo "=== PARTITIONS ==="
    lsblk -o NAME,SIZE,TYPE,FSTYPE,PARTTYPE,PARTUUID,UUID,MOUNTPOINTS
    sgdisk -p /dev/nvme0n1
    sgdisk -v /dev/nvme0n1

    echo "=== ZFS ==="
    zfs version
    zpool version

    echo "=== NVME ==="
    nvme list
    nvme smart-log /dev/nvme0

    echo "=== HARDWARE ==="
    lspci -nnk

    echo "=== NETWORK ==="
    rfkill list
    ip -br link

    echo "=== EFI SPACE ==="
    df -h /mnt/apple-efi 2>/dev/null || true

} 2>&1 | tee "$LOG"

echo "Report saved to $LOG"
