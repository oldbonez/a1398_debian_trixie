# Change the Login Screen Background (Debian 13 XFCE, LightDM)

## 1. Copy the image to a shared location

```bash
sudo cp ~/Pictures/mywallpaper.jpg /usr/share/backgrounds/
sudo chmod 644 /usr/share/backgrounds/mywallpaper.jpg
```

## 2. Install and open the settings tool

```bash
sudo apt install lightdm-gtk-greeter-settings
sudo lightdm-gtk-greeter-settings
```

## 3. Set the background

In the **Appearance** tab, set **Background** to:

```
/usr/share/backgrounds/mywallpaper.jpg
```

Close the window to save, then log out or reboot.

## Alternative: edit the config file

Edit `/etc/lightdm/lightdm-gtk-greeter.conf`:

```ini
[greeter]
background=/usr/share/backgrounds/mywallpaper.jpg
```

## Troubleshooting

- Check your display manager: `cat /etc/X11/default-display-manager` (should show `/usr/sbin/lightdm`).
- Make sure the image is readable by all users and not stored in your home folder.
