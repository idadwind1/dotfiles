import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: lid

    signal lidChanged(bool closed)
    signal reported(string percentage, string state)

    signal lowBattery(string percentage)
    property string lastChargeState: ""
    property int lastWarning: 0
    property bool reportRequested: false

    function checkWarning(level, state) {
        if (state !== "discharging") {
            if (state === "charging" || state === "fully-charged")
                lastWarning = 0;
            return false;
        }
        const threshold = [2, 5, 10].find(limit => level <= limit);
        if (threshold === undefined || (lastWarning && threshold >= lastWarning))
            return false;
        lastWarning = threshold;
        return true;
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: battery.running = true
    }

    function report() {
        reportRequested = true;
        battery.running = true;
    }

    Process {
        id: lidEvents
        property bool readingLidState: false
        command: ["stdbuf", "-oL", "dbus-monitor", "--system",
            "type='signal',sender='org.freedesktop.login1',path='/org/freedesktop/login1',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged',arg0='org.freedesktop.login1.Manager'"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                const field = line.trim();
                if (lidEvents.readingLidState) {
                    const state = field.match(/^variant\s+boolean\s+(true|false)$/);
                    if (state) {
                        const closed = state[1] === "true";
                        lid.lidChanged(closed);
                        if (closed)
                            afterWake.stop();
                        else
                            afterWake.restart();
                    }
                }
                lidEvents.readingLidState = field === 'string "LidClosed"';
            }
        }
    }

    Process {
        command: ["stdbuf", "-oL", "dbus-monitor", "--system",
            "type='signal',sender='org.freedesktop.UPower',path='/org/freedesktop/UPower/devices/DisplayDevice',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged'"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (line.trim() === 'string "State"')
                    refreshState.restart();
            }
        }
    }

    Timer {
        id: refreshState
        interval: 100
        onTriggered: {
            if (battery.running)
                restart();
            else
                battery.running = true;
        }
    }

    Timer {
        id: afterWake
        interval: 450
        onTriggered: lid.report()
    }

    Process {
        id: battery
        command: ["env", "LC_ALL=C", "upower", "-i", "/org/freedesktop/UPower/devices/DisplayDevice"]
        stdout: StdioCollector { id: batteryInfo }
        onExited: code => {
            const requested = lid.reportRequested;
            lid.reportRequested = false;
            if (code !== 0)
                return;
            const percentage = batteryInfo.text.match(/^\s*percentage:\s*(\d+(?:\.\d+)?%)/m);
            const state = batteryInfo.text.match(/^\s*state:\s*(\S+)/m);
            if (!percentage)
                return;
            const chargeState = state?.[1] ?? "";
            const known = chargeState !== "" && chargeState !== "unknown";
            const changed = known && lid.lastChargeState !== "" && chargeState !== lid.lastChargeState;
            if (known)
                lid.lastChargeState = chargeState;
            if (lid.checkWarning(parseFloat(percentage[1]), chargeState))
                lid.lowBattery(percentage[1]);
            else if (requested || changed)
                lid.reported(percentage[1], chargeState);
        }
    }
}
