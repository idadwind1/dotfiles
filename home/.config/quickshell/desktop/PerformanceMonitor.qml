import "../shared"
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: monitor
    property var metrics: []
    property var previous: null

    implicitWidth: 300
    implicitHeight: content.implicitHeight + 28

    Theme { id: theme }

    function rateText(bytesPerSecond) {
        const units = ["B/s", "KiB/s", "MiB/s", "GiB/s"];
        let unit = 0;
        while (bytesPerSecond >= 1024 && unit < units.length - 1) {
            bytesPerSecond /= 1024;
            unit++;
        }
        return bytesPerSecond.toFixed(unit === 0 ? 0 : 1) + " " + units[unit];
    }

    function update(snapshot) {
        let usage = 0;
        const delta = previous ? snapshot.total - previous.total : 0;
        if (delta > 0)
            usage = Math.max(0, Math.min(1, 1 - (snapshot.idle - previous.idle) / delta));
        metrics = [{ label: "CPU", value: usage,
            detail: previous ? Math.round(usage * 100) + "%" : "..." }].concat(snapshot.rows);
        const seconds = previous ? snapshot.sampleTime - previous.sampleTime : 0;
        let received = 0;
        let sent = 0;
        if (seconds > 0) {
            for (const name of Object.keys(snapshot.network)) {
                const before = previous.network[name];
                const current = snapshot.network[name];
                if (!before) continue;
                received += Math.max(0, current.rx - before.rx);
                sent += Math.max(0, current.tx - before.tx);
            }
        }
        metrics = metrics.concat([
            { label: "Processes", detail: String(snapshot.processes), value: 0, showBar: false },
            { label: "Network (up)", detail: seconds > 0 ? rateText(sent / seconds) : "...", value: 0, showBar: false },
            { label: "Network (down)", detail: seconds > 0 ? rateText(received / seconds) : "...", value: 0, showBar: false }
        ]);
        previous = snapshot;
    }

    Process {
        id: sample
        command: ["python3", Quickshell.env("HOME") + "/.config/quickshell/scripts/performance-status.py"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim()) monitor.update(JSON.parse(text));
            }
        }
    }
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: { if (!sample.running) sample.running = true; }
    }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: Qt.alpha(theme.background, 0.78)

        Column {
            id: content
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 14
            spacing: 10

            Repeater {
                model: monitor.metrics
                Column {
                    required property var modelData
                    width: content.width
                    spacing: 4

                    Item {
                        width: parent.width
                        height: label.implicitHeight
                        Text {
                            id: label
                            text: modelData.label
                            color: theme.text
                            font.family: theme.sansFont
                            font.pixelSize: 12
                        }
                        Text {
                            anchors.right: parent.right
                            text: modelData.detail
                            color: theme.mutedFill
                            font.family: theme.monoFont
                            font.pixelSize: 11
                        }
                    }
                    Rectangle {
                        visible: modelData.showBar !== false
                        width: parent.width
                        height: 4
                        radius: 2
                        color: theme.track
                        Rectangle {
                            width: parent.width * Math.max(0, Math.min(1, modelData.value))
                            height: parent.height
                            radius: parent.radius
                            color: theme.accent
                        }
                    }
                }
            }
        }
    }
}
