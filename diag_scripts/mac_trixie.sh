#!/bin/bash

set -euo pipefail

LOGFILE="/tmp/a1398-recon.log"

exec > >(tee -a "$LOGFILE") 2>&1

run() {
    echo
    echo "===== $* ====="
    if "$@"; then
        echo "[OK]"
    else
        status=$?
        echo "[FAILED: exit $status]"
    fi
}

echo "A1398 Debian reconnaissance"
date
uname -a

run sudo nvme list
run sudo nvme id-ctrl /dev/nvme0
run sudo lsblk -o NAME,SIZE,FSTYPE,PARTTYPE,PARTLABEL,UUID,MOUNTPOINTS
run sudo sgdisk -p /dev/nvme0n1
run sudo efibootmgr -v
run sudo lspci -nnk

echo
echo "Report saved to $LOGFILE"

