#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")" && pwd)
dest=$HOME
packages=false
activate=false
while (($#)); do
    case "$1" in
        --packages) packages=true ;;
        --activate) activate=true ;;
        --dest) dest=${2:?Missing destination}; shift ;;
        -h|--help) echo "Usage: ./installer.sh [--packages] [--activate] [--dest DIRECTORY]"; exit ;;
        *) echo "Unknown argument: $1" >&2; exit 2 ;;
    esac
    shift
done
if $activate && [[ $(realpath -m "$dest") != "$(realpath "$HOME")" ]]; then
    echo "--activate requires the current user's home" >&2; exit 2
fi
if $packages; then
    mapfile -t deps < "$repo/packages.txt"
    sudo pacman -S --needed "${deps[@]}"
fi

python3 - "$repo/home" "$dest" <<'PY'
from pathlib import Path
import os, shutil, sys
source, target = (Path(p).resolve() for p in sys.argv[1:])
if target == source or source in target.parents:
    sys.exit("Choose a destination outside the source tree")
installed = skipped = 0
for src in sorted(source.rglob("*")):
    if src.is_dir() and not src.is_symlink():
        continue
    rel = src.relative_to(source)
    dst = target / rel
    if any((target / part).is_symlink() for part in rel.parents) or os.path.lexists(dst):
        print("Keeping", dst)
        skipped += 1
        continue
    dst.parent.mkdir(parents=True, exist_ok=True)
    if src.is_symlink():
        dst.symlink_to(os.readlink(src))
    elif rel.as_posix() in (".config/hypr/hyprpaper.conf", ".config/hypr/hyprlock.conf"):
        dst.write_text(src.read_text().replace("~/sea.png", str(target / "sea.png")))
    else:
        shutil.copy2(src, dst)
    installed += 1
print(f"Installed {installed} files; kept {skipped} existing paths.")
PY
if $activate; then
    fc-cache "$HOME/.local/share/fonts"
    gsettings set org.gnome.desktop.interface icon-theme Adwaita-Frappe-Blue-Text
    gsettings set org.gnome.desktop.interface gtk-theme catppuccin-frappe-pink-standard+default
    gsettings set org.gnome.desktop.interface color-scheme prefer-dark
    systemctl --user daemon-reload
    systemctl --user enable --now bedtime-reminder.timer
fi
