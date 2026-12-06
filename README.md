# my dot files

my dot files

![demo](demo.png)

![demo suzume](demo_suzume.png)

my philosophy here is to have maximized screen space for apps and be as minimalist as possible. so i completely removed
task bar or any kind of bar, considering the fact that i rarely even use it when i can just use keyboard shortcuts to navigate. i replaced taskbar with something like the apple dynamic island. info youd see in taskbar now only shows when you ask them to (by clicking shortcuts) and pops up like a notification.

![time pop up](popup.png)

more screen space helps my adhd a lot

font i used: [Jua](https://fonts.google.com/specimen/Jua)

## Install

```sh
sudo pacman -Syu # update pacman on arch linux. do what applies on ur distro
bash ./installer.sh --packages --activate
```

run `bash ./installer.sh` to copy files only (skips existing files). use `./installer.sh --dest /tmp/preview` to preview the installed files

## Customize
if you wanna change your wallpaper, edit `~/.config/hypr/hyprpaper.conf`. restart hyprpaper for the changes to take effect. lock screen wallpaper path is in `~/.config/quickshell/Settings.qml` (`wallpaperPath`)

fonts and themes and other quickshell configurations are also in `~/.config/quickshell/Settings.qml`. if you dont want any of the widgets disable them in this file. add custom themes in `~/.config/quickshell/shared/Theme.qml`

i also put this log overlay on the wallpaper cus i think its fire. if you think this is ass disable it in the config file.

if you want to change any hyprland configurations, do it in `~/.config/hypr/custom/`

## Keybind cheat sheet
### Launchers and session

| Shortcut | Action |
| --- | --- |
| Super + T | open terminal |
| Super + E | open file explorer |
| Super + W | open browser |
| Alt + Space | launch pad (drun menu) |
| Super + R | run menu |
| Super + V | clipboard history |
| Super + L | lock the session |

### Windows and zoom

| Shortcut | Action |
| --- | --- |
| Super + Q | close focused window. |
| Super + *arrow keys* | focus the window in that direction. |
| Super + Alt + Space | toggle floating |
| Super + D | toggle maximized mode |
| Super + F | toggle fullscreen |
| Super + J | toggle the split direction in the dwindle layout |
| Super + left-button drag | move a window |
| Super + right-button drag | resize a window |
| Super + = or Super + Shift + = | zoom in |
| Super + − | zoom out |

### Workspaces and scratchpad

| Shortcut | Action |
| --- | --- |
| Super + *numbers* | switch workspace |
| Super + Shift + *numbers* | move focused window to workspace |
| Super + scroll down / up | go to the next / previous existing workspace |
| three finger horizontal swipe | switch workspaces on the touchpad |
| Super + Tab or hold Super | show workspaces |
| Super + S | show special workspace |
| Super + Alt + S | send the focused window to special workspace |

### Capture and color

| Shortcut | Action |
| --- | --- |
| Super + Shift + S or Print Screen | screenshot |
| Super + Shift + R | start or stop a region recording |
| Super + Shift + C | pick a color and copy to clipboard |

### Quickshell and media

| Shortcut | Action |
| --- | --- |
| Super + C | notification center |
| Super + Shift + D | toggle do not disturb |
| Super + B | show battery status |
| Super + K | toggle desktop widgets |
| Super + X | show  time and date |
| Super + Z | show tray icons |
| Super + M | show  current track in the media popup |
| Super + N | skip to the next track on the widgets player |
| Super + Shift + N | go to previous track |
| Super + Alt + N | play or pause |
