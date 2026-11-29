import ".." as Config
import "../shared"
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Column {
    id: worldClocks
    readonly property Config.Settings settings: Config.Settings {}
    required property date date
    property bool expanded: false
    property var zones: []
    readonly property real naturalWidth: zoneGrid.implicitWidth
    spacing: 0

    Theme { id: theme }

    function timeAt(offset) {
        const shifted = new Date(date.getTime() + offset * 1000);
        const pad = n => String(n).padStart(2, "0");
        return pad(shifted.getUTCHours()) + ":" + pad(shifted.getUTCMinutes())
            + (expanded ? ":" + pad(shifted.getUTCSeconds()) : "");
    }

    Process {
        id: zoneOffsets
        command: ["python3", Quickshell.env("HOME") + "/.config/quickshell/scripts/world-clock-zones.py"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: { if (text.trim()) worldClocks.zones = JSON.parse(text); }
        }
    }
    // Refresh timezone rules independently of the second-by-second clock display.
    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: { if (!zoneOffsets.running) zoneOffsets.running = true; }
    }

    GridLayout {
        id: zoneGrid
        width: worldClocks.width
        columns: 3
        columnSpacing: 12
        rowSpacing: 0

        Repeater {
            model: worldClocks.zones.length * 3
            Text {
                required property int index
                readonly property var zone: worldClocks.zones[Math.floor(index / 3)]
                readonly property int column: index % 3
                text: column === 0 ? (worldClocks.expanded ? zone.name : zone.abbreviation)
                    : column === 1 ? worldClocks.settings.displayDigits(worldClocks.timeAt(zone.offset))
                    : "(" + worldClocks.settings.displayDigits(zone.difference) + ")"
                Layout.fillWidth: column === 0
                Layout.alignment: column === 2 ? Qt.AlignRight : Qt.AlignLeft
                color: theme.mutedFill
                font.family: theme.monoFont
                font.pixelSize: 12
            }
        }
    }
}
