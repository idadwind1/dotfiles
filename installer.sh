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
  --dest)
    dest=${2:?Missing destination}
    shift
    ;;
  -h | --help)
    echo "Usage: ./installer.sh [--packages] [--activate] [--dest DIRECTORY]"
    exit
    ;;
  *)
    echo "Unknown argument: $1" >&2
    exit 2
    ;;
  esac
  shift
done
if $activate && [[ $(realpath -m "$dest") != "$(realpath "$HOME")" ]]; then
  echo "--activate requires the current user's home" >&2
  exit 2
fi
# Keep the caller's input available while Python reads this script from stdin.
python3 - "$repo" "$dest" "$packages" "$activate" 3<&0 <<'PYTHON'
from pathlib import Path
import os, shlex, shutil, subprocess, sys

repo, target = (Path(p).resolve() for p in sys.argv[1:3])
source = repo / "home"
if target == source or source in target.parents:
    sys.exit("Choose a destination outside the source tree")

answers = os.fdopen(3, "rb", buffering=0)
approve_all = False

def approve(action):
    global approve_all
    if approve_all:
        return True
    while True:
        print(f"{action}  [y]es / [n]o / [a] yes for all: ", end="", flush=True, file=sys.stderr)
        answer = answers.readline()
        if not answer:
            sys.exit("Input closed. Installation stopped.")
        choice = answer.decode().strip().lower()
        if choice in ("a", "all", "yesforall", "yes for all"):
            approve_all = True
            return True
        if choice in ("y", "yes", "n", "no"):
            return choice in ("y", "yes")

def run(*command):
    if approve(shlex.join(command)):
        subprocess.run(command, stdin=answers, check=True)

if sys.argv[3] == "true":
    run("sudo", "pacman", "-S", "--needed", *(repo / "packages.txt").read_text().split())

installed = skipped = declined = 0
for src in sorted(source.rglob("*")):
    if src.is_dir() and not src.is_symlink():
        continue
    rel = src.relative_to(source)
    dst = target / rel
    if any((target / part).is_symlink() for part in rel.parents) or os.path.lexists(dst):
        print("Keeping", dst)
        skipped += 1
        continue
    if not approve(f"Install {dst}"):
        declined += 1
        continue
    dst.parent.mkdir(parents=True, exist_ok=True)
    if src.is_symlink():
        dst.symlink_to(os.readlink(src))
    elif rel.as_posix() in (".config/hypr/hyprpaper.conf", ".config/hypr/hyprlock.conf"):
        dst.write_text(src.read_text().replace("~/sea.png", str(target / "sea.png")))
    else:
        shutil.copy2(src, dst)
    installed += 1
print(f"Installed {installed} files, kept {skipped} existing paths, declined {declined}.")

if sys.argv[4] == "true":
    run("fc-cache", str(target / ".local/share/fonts"))
    for key, value in (
        ("icon-theme", "Adwaita-Frappe-Blue-Text"),
        ("gtk-theme", "catppuccin-frappe-pink-standard+default"),
        ("color-scheme", "prefer-dark"),
    ):
        run("gsettings", "set", "org.gnome.desktop.interface", key, value)
    run("systemctl", "--user", "daemon-reload")
    run("systemctl", "--user", "enable", "--now", "bedtime-reminder.timer")
PYTHON
