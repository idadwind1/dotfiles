import "../shared"
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: visualizer

    property var levels: Array(48).fill(0)
    Theme { id: theme }

    Process {
        id: cava
        command: ["/usr/bin/cava", "-p",
            Quickshell.env("HOME") + "/.config/quickshell/cava.conf"]
        running: true
        onExited: {
            visualizer.levels = Array(48).fill(0);
            restartCava.start();
        }
        stdout: SplitParser {
            onRead: line => {
                const values = line.trim().split(";").filter(value => value.length > 0).map(Number);
                if (values.length === 48)
                    visualizer.levels = values;
            }
        }
    }

    Timer {
        id: restartCava
        interval: 2000
        onTriggered: cava.running = true
    }

    Row {
        anchors.fill: parent
        spacing: 4

        Repeater {
            model: 48

            Item {
                required property int index
                width: (visualizer.width - 47 * 4) / 48
                height: visualizer.height

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.max(0, Math.min(1, visualizer.levels[index] / 1000)) * parent.height
                    radius: 2
                    color: Qt.alpha(theme.accent, 0.35)
                }
            }
        }
    }
}
