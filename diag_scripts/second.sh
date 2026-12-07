#!/bin/bash
set -euo pipefail

LOGFILE="/tmp/a1398-recon-2.log"
exec > >(tee "$LOGFILE") 2>&1
PATH=${PATH}:/sbin
run() {
    echo
    echo "===== $* ====="
    if "$@"; then
        echo "[OK]"
    else
        status=$?
        echo "[FAILED: $status]"
    fi
}

echo "A1398 second reconnaissance"
date

run sudo nvme list
run sudo nvme id-ctrl /dev/nvme0
run sudo nvme id-ns /dev/nvme0n1
run sudo sgdisk -p /dev/nvme0n1
run sudo sgdisk -v /dev/nvme0n1
run efibootmgr -v
run sudo /sbin/blkid
run sudo fdisk -l /dev/nvme0n1

echo
echo "EFI variables:"
ls -la /sys/firmware/efi/efivars 2>&1 || true

echo
echo "Report: $LOGFILE"

