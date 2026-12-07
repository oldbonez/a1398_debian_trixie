# MacBook Pro Mid-2015 (A1398) --- Debian 13 Trixie Setup and Configuration

A consolidated build record and repeatable configuration guide for the
15-inch Mid-2015 MacBook Pro, using Debian Trixie, encrypted ZFS with
ZFSBootMenu, XFCE/X11, macOS-style keyboard shortcuts, and a two-tier
package-management workflow.

> **Status convention** - **Configured / recorded**: described as
> already applied in the source notes or confirmed during setup. - **To
> do / verify**: a repeatable step or a setting that still needs to be
> applied or checked on the actual machine. - Recheck device names,
> UUIDs, package versions, and router labels before applying commands.
> This is a build record, not a reason to repeat destructive storage
> operations.

## 1. Machine and operating-system baseline

  -----------------------------------------------------------------------
  Item                                Configuration
  ----------------------------------- -----------------------------------
  Hardware                            Apple MacBook Pro 15-inch Retina,
                                      Mid-2015, A1398 / MacBookPro11,5

  Memory                              16 GB

  Internal storage                    OWC Aura Pro X2 1 TB NVMe

  OS                                  Debian 13 Trixie

  Desktop                             XFCE 4, X11

  Display manager                     LightDM with GTK greeter

  Boot manager                        ZFSBootMenu

  Root filesystem                     Native-encrypted OpenZFS pool
                                      `rpool`

  Network manager                     NetworkManager

  Audio                               PipeWire / WirePlumber

  Shell                               Bash unless changed explicitly
  -----------------------------------------------------------------------

### Relevant hardware notes

-   Intel integrated graphics: `i915`.
-   AMD Radeon R9 M370X: `radeon`.
-   Broadcom BCM43602 Wi-Fi: `brcmfmac`.
-   Internal Bluetooth: Apple/Broadcom USB Bluetooth controller.
-   Internal keyboard and trackpad: Apple keyboard / `bcm5974`.
-   Logitech MX Master 3 for Mac: Bluetooth; connection has been
    intermittent. The built-in trackpad has proved more reliable, so no
    experimental Bluetooth tuning is part of this baseline.

## 2. Storage, ZFS and boot

The installed system uses an encrypted ZFS root pool and ZFSBootMenu. Do
not recreate the pool or swap zvol as part of routine maintenance.

### Pool and dataset layout

Pool: `rpool`

Root dataset: `rpool/ROOT/debian`

Other datasets recorded:

``` text
rpool/ROOT/debian       /
rpool/home              /home
rpool/DATA/files        /data
rpool/var/log           /var/log
rpool/var/cache         /var/cache
rpool/var/tmp           /var/tmp
rpool/tmp               /tmp
```

The pool uses native ZFS encryption (AES-256-GCM), LZ4 compression,
`ashift=12`, `autotrim=on`, POSIX ACLs, `xattr=sa`, and `relatime=on`.
The ZFSBootMenu key source is `rpool/ROOT/debian`. The root key file is
included in the Debian initramfs with restrictive permissions, so
ZFSBootMenu prompts for the passphrase and the installed initramfs can
then unlock the pool.

EFI System Partition: - FAT32 UUID recorded: `0FB8-791E` - Mounted at
`/boot/efi`

### Safe verification

``` bash
zpool status
zpool get bootfs rpool
zfs list -o name,mountpoint,used,avail
findmnt /
findmnt /tmp
findmnt /var/tmp
```

The `/tmp` and `/var/tmp` checks confirm that the intended ZFS datasets
are mounted after boot.

### Boot-entry verification

``` bash
sudo efibootmgr -v
```

Check that the standard ZFSBootMenu entry is first in `BootOrder` and
that the recovery entry remains available. Do not delete stale Apple
firmware entries merely because they refer to the former macOS
installation; first confirm the working ZFSBootMenu and recovery paths.

## 3. Swap, memory pressure and suspend

### Decisions

-   **Hibernation is intentionally not configured.** Resuming from a ZFS
    zvol is not a supported/safe design for this setup and can risk pool
    corruption.
-   **Suspend-to-RAM is used instead.** The recorded
    `/sys/power/mem_sleep` output was `s2idle [deep]`, meaning `deep`
    (S3-style suspend) was selected. No `resume=` kernel parameter is
    used.
-   ZFSBootMenu is used instead of GRUB; there is no GRUB resume
    configuration.

### Swappiness

Configured in `/etc/sysctl.d/99-swappiness.conf`:

``` ini
vm.swappiness=10
```

Check:

``` bash
cat /etc/sysctl.d/99-swappiness.conf
sysctl vm.swappiness
```

### Swap zvol --- recorded final state

The swap zvol is `rpool/ROOT/debian/swap`, size 24 GiB. It was destroyed
and recreated during the tuning process; **do not repeat that
operation** unless deliberately rebuilding swap after a verified backup
and with a clear recovery plan.

  Property                    Previous value   Recorded final value
  ------------------------- ---------------- ----------------------
  `volsize`                              24G                    24G
  `volblocksize`                         16K                     4K
  `compression`                          off                    zle
  `sync`                              always                 always
  `logbias`                          latency             throughput
  `primarycache`                         all               metadata
  `secondarycache`                       all                   none
  `com.sun:auto-snapshot`              unset                  false

The 4K `volblocksize` produced a ZFS warning because it is below the
default minimum of 16K. It was intentionally retained to match the
system page size. Encryption is inherited from the parent dataset.

### Recorded swap UUID and fstab entry

The source notes record this UUID:

``` text
ec2721c4-2fd1-4b1a-9919-e684bbf435ed
```

Expected `/etc/fstab` line in that snapshot:

``` fstab
UUID=ec2721c4-2fd1-4b1a-9919-e684bbf435ed none swap defaults 0 0
```

**Verify the live UUID before editing `/etc/fstab`**; a later recreation
or reformat changes it:

``` bash
sudo blkid /dev/zvol/rpool/ROOT/debian/swap
swapon --show
grep -nE 'swap|resume' /etc/fstab /etc/initramfs-tools/conf.d/* 2>/dev/null
```

The recorded checks showed `/dev/zd0`, 24G, 0B used, priority -2, and no
resume configuration under `/etc/initramfs-tools/`.

### Suspend test

``` bash
cat /sys/power/mem_sleep
sudo systemctl suspend
```

The machine previously resumed successfully from suspend-to-RAM.
Hibernation remains out of scope.

## 4. Debian APT as the primary package manager

Use Debian APT for the operating system, desktop environment, drivers,
firmware, system services, and packages that integrate with Debian.

Refresh package metadata:

``` bash
sudo apt update
```

### Install the complete Debian XFCE desktop task

For the Debian-supported XFCE desktop task, install:

``` bash
sudo apt install task-xfce-desktop
```

`task-xfce-desktop` pulls in the XFCE desktop task and its expected
desktop components. Its recommended packages include XFCE goodies and
power management, LightDM screen locking, NetworkManager's tray applet
and connection editor, office applications, a graphical package manager,
media tools, accessibility tools, and printing/scanning utilities.
Review APT's proposed changes before confirming.

To preview the transaction first:

``` bash
sudo apt -s install task-xfce-desktop
```

The Live-session task is not the same thing as the installed desktop
task; do not install live-session/installer packages merely to obtain
the normal XFCE desktop.

### Explicit desktop and utility packages

The following package list records the chosen desktop stack and useful
supporting applications. APT will skip packages already installed:

``` bash
sudo apt install \
  xfce4 xfce4-goodies \
  lightdm lightdm-gtk-greeter lightdm-gtk-greeter-settings \
  xfce4-power-manager xfce4-terminal xfce4-xkb-plugin \
  thunar mousepad ristretto \
  plank pavucontrol \
  pipewire wireplumber pipewire-pulse \
  network-manager network-manager-gnome \
  firefox-esr \
  fonts-cantarell fonts-noto fonts-liberation \
  pciutils usbutils lshw dmidecode hwinfo inxi \
  ethtool rfkill iw wireless-tools iproute2 iputils-ping \
  dnsutils curl wget git \
  smartmontools nvme-cli lm-sensors acpi upower efibootmgr mokutil \
  firmware-brcm80211 firmware-amd-graphics wireless-regdb
```

If a package name is unavailable in the configured Debian repositories,
check it with `apt-cache policy PACKAGE` rather than substituting an
unrelated package.

## 5. XFCE session and desktop

The chosen desktop is XFCE on X11, with LightDM as the display manager.

Useful components: - `xfce4-panel`, `xfce4-settings`, `xfce4-session`,
`xfce4-power-manager` - Thunar file manager - XFCE Terminal - Mousepad
text editor - Ristretto image viewer - NetworkManager applet - PipeWire
and WirePlumber - Plank dock (optional)

After installing the full task, review the XFCE session and remove
duplicate launchers or applets if both the task and manually selected
packages add similar entries.

### Trackpad

The built-in trackpad has been more dependable than the Bluetooth mouse.
Configure it under **Settings → Mouse and Touchpad**. Suggested
preferences to test:

-   Two-finger scrolling
-   Tap-to-click
-   Two-finger secondary click
-   Natural scrolling, if preferred
-   Disable touchpad while typing, if available

Check the detected device and driver:

``` bash
xinput list
libinput list-devices
```

### Dark appearance and dock

Choose the preferred GTK theme, icon theme, and wallpaper in XFCE
Appearance and Desktop settings. Plank can be configured from its
preferences or by right-clicking its dock when supported by the
installed version.

## 6. LightDM GTK+ Greeter settings and login background

Install the greeter and its settings editor:

``` bash
sudo apt install lightdm lightdm-gtk-greeter lightdm-gtk-greeter-settings
```

The `lightdm-gtk-greeter-settings` package provides a graphical editor
for the GTK greeter configuration.

### Open the settings editor

From XFCE, open **Applications → Settings → LightDM GTK+ Greeter
Settings** (the exact menu grouping/name can vary). If it is not visible
in the menu, try:

``` bash
lightdm-gtk-greeter-settings
```

Authenticate when the tool requests administrative permission.

### Configure the greeter

Use the editor to set the desired login-screen appearance: - Background
image - GTK theme - Icon theme - Font - Clock and panel indicators -
User list / user image behaviour, if offered - Other available greeter
display options

Keep the greeter visually consistent with the XFCE desktop, but remember
that the greeter is a separate system-level session: it does not
automatically inherit the logged-in user's XFCE wallpaper or theme
settings.

### Background image

Prefer a stable, system-readable image path rather than an image inside
a user's private home directory. For example, create a shared background
directory:

``` bash
sudo install -d -m 0755 /usr/local/share/backgrounds
```

Copy the chosen image into that directory (replace the source filename
with the actual image):

``` bash
sudo install -m 0644 "$HOME/Pictures/login-background.jpg" \
  /usr/local/share/backgrounds/login-background.jpg
```

Then select:

``` text
/usr/local/share/backgrounds/login-background.jpg
```

in the greeter settings editor.

If configuring manually, the GTK greeter configuration is normally:

``` text
/etc/lightdm/lightdm-gtk-greeter.conf
```

with a `[greeter]` section and a `background=` entry, for example:

``` ini
[greeter]
background=/usr/local/share/backgrounds/login-background.jpg
```

Use the settings editor where possible so the greeter's other options
remain consistent. Do not restart LightDM while relying on the current
graphical session unless you are ready to return to the login screen;
log out or reboot to test the final appearance.

## 7. macOS-style Command shortcuts with keyd

### Desired behaviour

Use the Mac Command key for common desktop shortcuts without globally
swapping Command and Control. This preserves normal Linux terminal
controls:

  Shortcut   Expected behaviour
  ---------- ---------------------------------------
  Ctrl+C     Interrupt foreground process (SIGINT)
  Ctrl+Z     Suspend foreground process
  Ctrl+D     EOF
  ⌘+C        Copy
  ⌘+V        Paste
  ⌘+X        Cut
  ⌘+A        Select all
  ⌘+Z        Undo
  ⌘+S        Save
  ⌘+F        Find
  ⌘+W        Close tab/window
  ⌘+\]       Next keyboard layout

The attached working configuration maps the **left Command key** to a
`cmd` layer. The right Command key is not remapped in that exact
configuration. Add the corresponding `rightmeta` line only if you
explicitly want both Command keys to behave identically.

### Remove the old XKB Command/Control swaps

Do not leave these options enabled when keyd is handling Command
shortcuts:

``` text
ctrl:swap_lwin_lctl
ctrl:swap_rwin_rctl
```

Inspect XFCE's layout configuration:

``` bash
xfconf-query -c keyboard-layout -lv
setxkbmap -query
```

Keep the keyboard model, layouts, and variants:

``` text
model:      apple
layout:     us,bg,de
variant:    mac,bekl,mac
```

Do not remove the layout-switching option unless intentionally changing
the layout-switching method. The former `grp:alt_space_toggle` setting
was used for Alt+Space switching; the current preferred layout hotkey is
⌘+\].

### Install and enable keyd

``` bash
sudo apt update
sudo apt install keyd
sudo systemctl enable --now keyd
systemctl status keyd
```

### Identify physical key names

Use the actual `keyd` command names:

``` bash
sudo keyd monitor
```

Press the left Command key and a normal Control key, then stop the
monitor with Ctrl+C. The source notes identified them as `leftmeta` and
`leftcontrol`. Confirm on the installed system before relying on those
names.

### Working configuration from the attached notes

Edit:

``` bash
sudoedit /etc/keyd/default.conf
```

Contents:

``` ini
[ids]
*

[main]
leftmeta = layer(cmd)

[cmd]
c = C-c
v = C-v
x = C-x
a = C-a
z = C-z
s = C-s
f = C-f
w = C-w
```

Optional: to make the right Command key behave the same way, add this
under `[main]`:

``` ini
rightmeta = layer(cmd)
```

The wildcard `[ids] *` applies to keyboards matched by keyd. If an
unusual keyboard or input device behaves unexpectedly, identify it with
`keyd monitor` and use an explicit device match/exclusion rather than
guessing an ID.

### Validate and reload

``` bash
sudo keyd check
sudo keyd reload
sudo systemctl status keyd
sudo journalctl -u keyd -n 50 --no-pager
```

The correct command names are `keyd monitor`, `keyd reload`, and
`keyd check` (not `keyd.rvaiya monitor` or `keyd.rvaiya reload`).

If a bad keyd configuration makes input unusable, keyd documents the
emergency sequence **Backspace + Escape + Enter** to terminate its
remapping. Keep a terminal or alternate input path available while
testing.

### Keyboard layout switching with ⌘+\]

The layout order is:

1.  US (`mac`)
2.  Bulgarian BDS (`bekl`)
3.  German (`mac`)

The installed `xkb-switch` executable is at:

``` text
/usr/local/bin/xkb-switch
```

Test it:

``` bash
/usr/local/bin/xkb-switch -l
/usr/local/bin/xkb-switch -n
```

In XFCE, open **Settings → Keyboard → Application Shortcuts**, add:

``` bash
/usr/local/bin/xkb-switch -n
```

When XFCE asks for the shortcut, press **left Command + \]**. With the
keyd layer above, the unmapped `]` key should pass through with the
Command modifier, allowing XFCE to see the Command-based shortcut.
Verify the actual shortcut shown by XFCE and test cycling through all
three layouts.

Do not reintroduce a global Command/Control XKB swap. It was removed
because it interfered with the Command-based layout-switch shortcut.

### Troubleshooting

``` bash
setxkbmap -query
xfconf-query -c keyboard-layout -lv
sudo keyd monitor
sudo keyd check
sudo journalctl -u keyd -n 50 --no-pager
```

## 8. Homebrew on Linux as a secondary package manager

Debian APT remains the **primary** package manager for system packages,
desktop components, firmware, drivers, libraries, and services. Homebrew
(historically called Linuxbrew on Linux) is an **additional, user-level
package manager** for selected command-line tools or newer developer
utilities.

Avoid installing the same system-critical package through both APT and
Homebrew. Do not use Homebrew to replace Debian's kernel, systemd,
OpenZFS, graphics drivers, firmware, LightDM, XFCE, or other core OS
packages.

### Install prerequisites

``` bash
sudo apt install build-essential procps curl file git
```

### Install Homebrew

Use the official Homebrew installer and read its prompts before
accepting changes:

``` bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

The default Linux prefix is:

``` text
/home/linuxbrew/.linuxbrew
```

The Homebrew installation should be owned and writable by its designated
user; do not run ordinary `brew install` commands with `sudo`.

### Add Homebrew to Bash

For Bash, add the following to `~/.bashrc`:

``` bash
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
```

Apply it to the current terminal:

``` bash
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
```

Verify:

``` bash
brew --version
brew doctor
```

If using another shell, follow the Homebrew Linux documentation for that
shell's startup file.

### Use a Brewfile

A Brewfile makes the selected Homebrew packages reproducible. Create one
in the home directory:

``` bash
mkdir -p ~/.config/homebrew
nano ~/.config/homebrew/Brewfile
```

Example starter Brewfile (CLI utilities only; adjust to taste):

``` ruby
brew "bat"
brew "bottom"
brew "dust"
brew "eza"
brew "fd"
brew "fzf"
brew "jq"
brew "ripgrep"
brew "starship"
brew "tldr"
brew "zoxide"
```

Install the declared packages:

``` bash
brew bundle --file="$HOME/.config/homebrew/Brewfile"
```

List packages in the Brewfile:

``` bash
brew bundle list --file="$HOME/.config/homebrew/Brewfile"
```

Check whether all dependencies are installed:

``` bash
brew bundle check --file="$HOME/.config/homebrew/Brewfile"
```

Do not run `brew bundle cleanup --force` casually: cleanup can uninstall
Homebrew-managed packages not declared in the selected Brewfile. A
Brewfile is a second package manifest, not a replacement for
`/var/lib/dpkg` or APT.

## 9. Router Wi-Fi security and compatibility

### Target configuration

Configure the router's two bands separately if its interface supports
per-band security settings:

  --------------------------------------------------------------------------
  Band              Security mode        Authentication    Cipher
  ----------------- -------------------- ----------------- -----------------
  5 GHz             WPA2/WPA3-Personal   WPA2-PSK +        AES/CCMP
                    transition / mixed   WPA3-SAE          
                    mode                                   

  2.4 GHz           WPA2-Personal        PSK               AES/CCMP
  --------------------------------------------------------------------------

Router vendors may label the 5 GHz option as **WPA2/WPA3-Personal**,
**WPA2-PSK/WPA3-SAE**, **WPA3 transition mode**, or **PSK + SAE**. "SAE"
is the WPA3-Personal authentication method.

### 5 GHz: WPA2/WPA3 transition mode

Choose the mixed/transition mode that permits both: - WPA2-Personal
using PSK for older clients - WPA3-Personal using SAE for newer clients

Set the cipher to AES/CCMP. If the router exposes Protected Management
Frames (PMF/802.11w), use the vendor's transition-mode setting
(typically optional/capable rather than disabled or forced-required if
that would reject WPA2 clients). WPA3-only mode requires PMF and would
defeat the compatibility goal for WPA2-only clients.

### 2.4 GHz: WPA2-Personal for legacy compatibility

Choose WPA2-Personal / WPA2-PSK and AES/CCMP. Avoid WPA/TKIP legacy
compatibility modes. This band is deliberately kept WPA2-only to
accommodate older 2.4 GHz devices.

### Apply carefully

1.  Save or record the current router configuration first.
2.  Change one band at a time.
3.  Apply the 5 GHz transition-mode setting and reconnect a WPA3-capable
    client.
4.  Verify that WPA2-only clients can still connect to the 5 GHz
    transition-mode network if needed.
5.  Apply the 2.4 GHz WPA2-PSK/AES setting and test older devices.
6.  If the router allows separate SSIDs, distinct names for the bands
    can make compatibility testing and client selection easier. If using
    one shared SSID, ensure the router supports different security
    settings per band without breaking roaming.

Exact menu names vary by router manufacturer and firmware. Do not assume
that a setting named simply "WPA3" means transition mode; confirm that
both PSK and SAE are enabled for the 5 GHz network.

## 10. Post-change verification checklist

### Boot and storage

-   [ ] ZFSBootMenu standard entry boots successfully.
-   [ ] ZFSBootMenu recovery entry remains available.
-   [ ] `zpool status` is healthy.
-   [ ] `/`, `/tmp`, and `/var/tmp` mount from the intended ZFS
    datasets.
-   [ ] Swap zvol is active and has the expected live UUID.
-   [ ] No `resume=` parameter or ZFS-zvol hibernation setup has been
    introduced.
-   [ ] Suspend-to-RAM and resume work.

### Desktop and greeter

-   [ ] `task-xfce-desktop` is installed.
-   [ ] LightDM and `lightdm-gtk-greeter` are active.
-   [ ] `lightdm-gtk-greeter-settings` opens and saves configuration.
-   [ ] Login background is stored in a system-readable location.
-   [ ] XFCE session, network applet, audio, and power manager work.

### Keyboard

-   [ ] No `ctrl:swap_lwin_lctl` or `ctrl:swap_rwin_rctl` XKB options
    remain.
-   [ ] `keyd` is enabled and running.
-   [ ] ⌘+C/V/X/A/Z/S/F/W work in desktop applications.
-   [ ] Ctrl+C, Ctrl+Z, and Ctrl+D retain terminal semantics.
-   [ ] ⌘+\] cycles US → Bulgarian BDS → German.
-   [ ] Option keys retain their intended Alt / AltGr behaviour.

### Packages and network

-   [ ] `brew --version` works without `sudo`.
-   [ ] Brewfile installs and checks successfully.
-   [ ] 5 GHz WPA2/WPA3 transition mode accepts compatible clients.
-   [ ] 2.4 GHz WPA2-PSK/AES accepts older clients.
-   [ ] Wi-Fi reconnects after suspend and reboot.

## 11. Packages instaled additionally with apt

- flirc
- meld
- dino

## 12. Reference links

-   Debian Trixie XFCE task:
    https://packages.debian.org/trixie/task-xfce-desktop
-   Debian Trixie LightDM GTK Greeter Settings:
    https://packages.debian.org/trixie/lightdm-gtk-greeter-settings
-   Debian LightDM notes and greeter background configuration:
    https://wiki.debian.org/LightDM
-   keyd project and configuration documentation:
    https://github.com/rvaiya/keyd
-   Homebrew on Linux: https://docs.brew.sh/Homebrew-on-Linux
-   Homebrew Bundle and Brewfile:
    https://docs.brew.sh/Brew-Bundle-and-Brewfile
-   WPA3-Personal / SAE transition-mode overview:
    https://docs.zebra.com/us/en/mobile-computers/software/zebra-wpa3-ig-cisco-wlan-infrastructure/c-about-wpa3/c-wpa3-personal-sae.html


## 13. Acknowledgements

This documentation has been prepated with love, ChatGPT, Claude and Copilot.
