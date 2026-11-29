#!/usr/bin/env bash
export LC_ALL=C

read -r uptime_seconds _ </proc/uptime
uptime_minutes=$((${uptime_seconds%.*} / 60))
printf '%s@%s, up %dd %02dh %02dm\n' "$(whoami)" "$(uname -n)" \
  "$((uptime_minutes / 1440))" "$((uptime_minutes / 60 % 24))" "$((uptime_minutes % 60))"
printf 'Kernel: %s %s\n' "$(uname -s)" "$(uname -r)"

battery=$(upower -i /org/freedesktop/UPower/devices/DisplayDevice 2>/dev/null)
charge=$(awk '$1 == "percentage:" {print $2; exit}' <<<"$battery")
state=$(awk '$1 == "state:" {print $2; exit}' <<<"$battery")
case "$state" in
charging) battery_status=', Charging' ;;
fully-charged) battery_status=', Full' ;;
*) battery_status='' ;;
esac
printf 'Battery: %s%s\n' "${charge:-Unavailable}" "$battery_status"

controller=$(timeout 2 bluetoothctl show 2>/dev/null)
case "$controller" in
*"Powered: yes"*) bluetooth='On' ;;
*"Powered: no"*) bluetooth='Off' ;;
*) bluetooth='Unavailable' ;;
esac
printf 'Bluetooth: %s\n' "$bluetooth"

connections=$(nmcli --terse --escape no --fields TYPE,NAME connection show --active 2>/dev/null)
connection=$(awk '
    /^802-11-wireless:/ {sub(/^[^:]+:/, ""); if (!wifi) wifi=$0}
    /^802-3-ethernet:/ {sub(/^[^:]+:/, ""); if (!wired) wired=$0}
    !/^(loopback|tun|vpn|wireguard):/ && !other {sub(/^[^:]+:/, ""); other=$0}
    END {
        if (wired) print "Ethernet, " wired;
        else if (wifi) print "Wifi, " wifi;
        else if (other) print other;
    }
' <<<"$connections")
printf 'Connection: %s\n' "${connection:-Disconnected}"
