#identify disks
lsblk -o NAME,SIZE,MODEL,SERIAL,TRAN,FSTYPE,LABEL,MOUNTPOINTS
# gpt backup
sudo apt update
sudo apt install gdisk
command -v sgdisk
# mount flash

sudo mkdir -p /mnt/backup
sudo mount /dev/sdb1 /mnt/backup
sudo mkdir -p /mnt/backup/MacBook-Debian-Backup

#actual backup
sudo sgdisk --backup=/mnt/backup/MacBook-Debian-Backup/gpt-backup.bin /dev/nvme0n1

# readable backup

sudo sgdisk --print /dev/nvme0n1 \
  | sudo tee /mnt/backup/MacBook-Debian-Backup/gpt-layout.txt
# GPT structure
sudo sgdisk --verify /dev/nvme0n1 \
  | sudo tee /mnt/backup/MacBook-Debian-Backup/gpt-verify.txt

# expected output

no problems found

# generate gpt checksum
cd /mnt/backup/MacBook-Debian-Backup

sha256sum gpt-backup.bin > gpt-backup.sha256

sha256sum -c gpt-backup.sha256

# list backup contents
ls -lh /mnt/backup/MacBook-Debian-Backup/

#unmount

sync
sudo umount /mnt/backups

# test
sudo mkdir -p /mnt/esp
sudo mount -o ro /dev/nvme0n1p1 /mnt/esp
df -h /mnt/esp
sudo du -ah /mnt/esp | sort -h | tail -20

curl -fL https://get.zfsbootmenu.org/efi \
  -o /tmp/zbm-release.EFI

curl -fL https://get.zfsbootmenu.org/efi/recovery \
  -o /tmp/zbm-recovery.EFI


strings /tmp/zbm-release.EFI | grep -Ei \
'zfsbootmenu|version|cmdline|zfsbootmenu\.config' | head -40

trings /tmp/zbm-recovery.EFI | grep -Ei \
'zfsbootmenu|version|cmdline|recovery' | head -40
@.cmdline
Incompatible version
.cmdline
Unable to locate embedded .cmdline/.dtb sections in %ls, ignoring: %m
io.systemd.stub.kernel-cmdline-extra
sbat,1,SBAT Version,sbat,1,https://github.com/rhboot/shim/blob/main/SBAT.md
 !"#$%&'()*+,-./01234456789:;<=>?@ABCDEFGHIJ"", () REC->ino,offsetbytes"", __get_str(pathbuf)cmdlinepidi_size", ino, len:%l%u, ret:int) ((dev) >> 20))& ((1U << 20) - 1)long)plenravgcntnnmmd_wr_snnmmmdaaasnnmmmapp_wibmbcmfs_nscargcgccfs_cpmapp_rbmmfsfs_gdfs_nmriot = idx__print_symbolicalgtype, { COMPRESS_LZO, "LZO" }44ZSTD, "ZSTDORLE-RLE" }
3ERROR: Unknown version of unaccepted memory table
3ERROR: Unsupported properties proto version
3ERROR: Failed to set OS version via apple_set_os
KASLR disabled: 'nokaslr' on cmdline.
Failed to allocate space for tmp_cmdline

echo "=== Debian version ==="
cat /etc/os-release

echo "=== Kernel ==="
uname -r

echo "=== UEFI support ==="
test -d /sys/firmware/efi && echo "Booted in UEFI mode" || echo "Not UEFI"

echo "=== EFI variables ==="
ls /sys/firmware/efi/efivars >/dev/null 2>&1 \
  && echo "EFI variables accessible" \
  || echo "EFI variables unavailable"

echo "=== Mounted filesystems ==="
findmnt /mnt/esp
findmnt /mnt/backup

echo "=== Current boot entries ==="
sudo efibootmgr -v

sudo apt update
sudo apt install efibootmgr mokutil
