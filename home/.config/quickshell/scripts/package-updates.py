import shutil
import os
import subprocess
import sys


def pending(command, empty_exit):
    result = subprocess.run(
        command, capture_output=True, text=True, timeout=180,
        env={**os.environ, "LC_ALL": "C"},
    )
    if result.returncode == empty_exit and not result.stdout.strip() and not result.stderr.strip():
        return set()
    if result.returncode:
        raise RuntimeError(result.stderr.strip() or f"{command[0]} exited with {result.returncode}")
    return {
        line.split()[0] for line in result.stdout.splitlines() if " -> " in line
    }


try:
    packages = pending(["checkupdates", "--nocolor"], 2)
    if shutil.which("yay"):
        packages.update(pending(["yay", "-Qua", "--color", "never"], 1))
except (OSError, RuntimeError, subprocess.TimeoutExpired) as error:
    print(error, file=sys.stderr)
    print("unavailable")
else:
    print(len(packages))
