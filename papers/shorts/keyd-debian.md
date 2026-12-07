# MacBook Pro Mid-2015 (A1398) on Debian Trixie: macOS-Style Cmd Shortcuts with XFCE and keyd

## Goal

Configure Debian Trixie on a MacBook Pro A1398 to:

- Use **⌘ (Command)** shortcuts similar to macOS:
  - ⌘+C → Copy
  - ⌘+V → Paste
  - ⌘+X → Cut
  - ⌘+A → Select All
  - ⌘+Z → Undo
  - ⌘+S → Save
  - ⌘+F → Find
  - ⌘+W → Close Window/Tab
- Preserve Linux terminal behavior:
  - Ctrl+C → SIGINT
  - Ctrl+Z → Suspend
  - Ctrl+D → EOF
- Keep **⌘+]** assigned to keyboard layout switching via `xkb-switch`.
- Avoid globally swapping Command and Control.

---

# Environment

Hardware:

- Apple MacBook Pro Mid-2015 (A1398)

OS:

- Debian Trixie
- XFCE desktop
- X11 session

Keyboard layouts:

```bash
setxkbmap -query
```

Example output:

```text
rules:      evdev
model:      apple
layout:     us,bg,de
variant:    mac,bekl,mac
```

Layouts:

- US
- Bulgarian (bekl)
- German (mac)

---

# Initial Approach (Not Recommended)

Originally Command and Control were swapped through XKB:

```text
ctrl:swap_lwin_lctl
ctrl:swap_rwin_rctl
```

This allowed:

```text
⌘+C
⌘+V
```

to work naturally because Command became Control.

However, this broke:

```text
⌘ + ]
```

which was already used for keyboard layout switching.

Because Command was converted into Control, XFCE could no longer detect:

```text
Super + ]
```

shortcuts.

---

# Remove Command/Control Swapping

XFCE was managing keyboard settings through xfconf.

Verify configuration:

```bash
xfconf-query -c keyboard-layout -lv
```

Remove Control/Command swap options:

```bash
xfconf-query -c keyboard-layout \
-p /Default/XkbOptions/Compose \
-r
```

Log out and back in.

Verify:

```bash
setxkbmap -query
```

Expected:

```text
model:      apple
layout:     us,bg,de
variant:    mac,bekl,mac
```

No:

```text
ctrl:swap_lwin_lctl
ctrl:swap_rwin_rctl
```

should be present.

---

# Install keyd

Install:

```bash
sudo apt install keyd
```

Enable service:

```bash
sudo systemctl enable --now keyd
```

Check status:

```bash
systemctl status keyd
```

---

# Verify Key Names

Monitor input events:

```bash
sudo keyd.rvaiya monitor
```

Results:

Command key:

```text
leftmeta
```

Control key:

```text
leftcontrol
```

These are the identifiers used by keyd.

---

# Working keyd Configuration

File:

```text
/etc/keyd/default.conf
```

Contents:

```ini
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

Reload configuration:

```bash
sudo keyd.rvaiya reload
```

Verify:

```bash
sudo journalctl -u keyd -n 20
```

Expected:

```text
CONFIG: parsing /etc/keyd/default.conf
```

No errors should be present.

---

# Result

| Shortcut | Behavior |
|-----------|-----------|
| Ctrl+C | SIGINT |
| Ctrl+Z | Suspend |
| Ctrl+D | EOF |
| ⌘+C | Copy |
| ⌘+V | Paste |
| ⌘+X | Cut |
| ⌘+A | Select All |
| ⌘+Z | Undo |
| ⌘+S | Save |
| ⌘+F | Find |
| ⌘+W | Close Tab/Window |
| ⌘+] | Next Keyboard Layout |

---

# Keyboard Layout Switching

Keyboard layouts are cycled using:

```bash
xkb-switch -n
```

Bound in XFCE to:

```text
⌘ + ]
```

This configuration continues to work because Command remains `leftmeta` rather than being globally swapped to Control.

---

# Troubleshooting

View currently active XKB configuration:

```bash
setxkbmap -query
```

Monitor key events:

```bash
sudo keyd.rvaiya monitor
```

Reload keyd:

```bash
sudo keyd.rvaiya reload
```

View keyd logs:

```bash
sudo journalctl -u keyd -n 50
```

Check XFCE keyboard configuration:

```bash
xfconf-query -c keyboard-layout -lv
```

---

# Lessons Learned

- Do not globally swap Command and Control if Command-based desktop shortcuts are required.
- XFCE stores keyboard layout settings separately from `/etc/default/keyboard`.
- `keyd` layers provide a cleaner solution than XKB modifier swapping.
- Preserving Control as a real Control key keeps terminal shortcuts working correctly.
- Mapping only the required Command shortcuts provides a macOS-like experience while maintaining Linux-native behavior.