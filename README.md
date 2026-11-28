# Frappé desktop dotfiles

An Arch Linux desktop built around Hyprland's Lua configuration, Hyprpaper and Quickshell. Includes the lock screen, wallpaper widgets, notifications, clipboard launcher, recording and screenshot shortcuts, Kitty, Fish, Neovim, btop, fonts and Frappé themes.

## Install

On Arch with an up-to-date package database, log in as the new desktop user. From the checkout, run:

```sh
./installer.sh --packages --activate
```

Only package installation uses sudo. Activation needs a running user D-Bus and systemd session. Start Hyprland from your login manager or run `start-hyprland` from a TTY. Kitty launches Fish. The config targets Hyprland 0.57's Lua API and Quickshell 0.3.2.

Run `./installer.sh` to copy files only. Existing files and symlinked destination directories are skipped and reported. Try `./installer.sh --dest /tmp/frappe-preview` to inspect a staged install. Installed files are independent copies.

## Customize

Edit `~/.config/quickshell/Settings.qml` for widget switches, fonts, theme and lock wallpaper. The desktop wallpaper is configured in `~/.config/hypr/hyprpaper.conf`. Both start with the included `~/sea.png`. Personal Hyprland modules go in `~/.config/hypr/custom/`, which mirrors the shared modules and ships empty. The audio and Bluetooth widgets use your system's PipeWire and BlueZ services. The update counter uses checkupdates and optionally yay for AUR packages.

Super+L locks, Super+V opens clipboard history, Super+C opens notifications, Super+B shows battery status, and Super+Shift+R starts or stops a region recording.
