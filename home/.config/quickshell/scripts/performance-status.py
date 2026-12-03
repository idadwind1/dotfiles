#!/usr/bin/env python3
"""One snapshot; CPU deltas are calculated by the widget."""
import glob
import json
from pathlib import Path
import shutil
import subprocess
import time

# Physical interfaces avoid counting VPN/bridge traffic twice.
network = {}
for interface in Path('/sys/class/net').iterdir():
    if not (interface / 'device').exists():
        continue
    try:
        network[interface.name] = {
            'rx': int((interface / 'statistics/rx_bytes').read_text()),
            'tx': int((interface / 'statistics/tx_bytes').read_text()),
        }
    except (OSError, ValueError):
        pass
sample_time = time.monotonic()
processes = sum(entry.name.isdigit() for entry in Path('/proc').iterdir())

cpu = list(map(int, Path('/proc/stat').read_text().splitlines()[0].split()[1:9]))
mem = {line.split(':')[0]: int(line.split()[1]) for line in Path('/proc/meminfo').read_text().splitlines()}
used = mem['MemTotal'] - mem['MemAvailable']
rows = [{ 'label': 'RAM', 'value': used / mem['MemTotal'],
          'detail': f"{used / 1048576:.1f} / {mem['MemTotal'] / 1048576:.1f} GiB" }]
disk = shutil.disk_usage('/')
rows.append({'label': 'Disk', 'value': disk.used / disk.total,
             'detail': f'{disk.used / 2**30:.1f} / {disk.total / 2**30:.1f} GiB'})
for filename in sorted(glob.glob('/sys/class/drm/card*/device/gpu_busy_percent')):
    try:
        usage = int(Path(filename).read_text())
        rows.append({'label': 'GPU, AMD', 'value': usage / 100, 'detail': f'{usage}%'})
    except (OSError, ValueError):
        pass
try:
    result = subprocess.run(['nvidia-smi', '--query-gpu=utilization.gpu', '--format=csv,noheader,nounits'],
                            capture_output=True, text=True, timeout=2, check=True)
    for line in result.stdout.splitlines():
        usage = float(line.strip())
        rows.append({'label': 'GPU, NVIDIA', 'value': usage / 100, 'detail': f'{usage:.0f}%'})
except (OSError, ValueError, subprocess.SubprocessError):
    rows.append({'label': 'GPU, NVIDIA', 'value': 0, 'detail': 'Unavailable'})
print(json.dumps({'total': sum(cpu), 'idle': cpu[3] + cpu[4], 'rows': rows, 'network': network, 'sampleTime': sample_time, 'processes': processes}))
