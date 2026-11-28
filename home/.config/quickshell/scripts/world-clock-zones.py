#!/usr/bin/env python3
"""Resolve DST-aware city offsets relative to the system's local timezone."""
import json
from datetime import datetime, timezone
from zoneinfo import ZoneInfo

now = datetime.now(timezone.utc)
local_offset = now.astimezone().utcoffset().total_seconds()
rows = []
for abbreviation, name, zone in [
    ('NYC', 'New York', 'America/New_York'),
    ('LA', 'Los Angeles', 'America/Los_Angeles'),
    ('TKY', 'Tokyo', 'Asia/Tokyo'),
    ('LDN', 'London', 'Europe/London'),
]:
    offset = now.astimezone(ZoneInfo(zone)).utcoffset().total_seconds()
    minutes = round((offset - local_offset) / 60)
    hours, remainder = divmod(abs(minutes), 60)
    difference = f"{'+' if minutes >= 0 else '−'}{hours}h"
    if remainder:
        difference += f' {remainder}m'
    rows.append(dict(abbreviation=abbreviation, name=name, offset=offset, difference=difference))
print(json.dumps(rows))
