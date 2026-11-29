import "../shared"
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: overlay

    Theme { id: theme }

    readonly property int lineLimit: 180
    property var lines: []
    property var pendingLines: []

    clip: true

    Process {
        command: ["journalctl", "--boot", "--follow", "--lines",
            String(overlay.lineLimit), "--output=short", "--no-pager", "--quiet"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                overlay.pendingLines.push(line);
                if (overlay.pendingLines.length > overlay.lineLimit)
                    overlay.pendingLines.shift();
                if (!refresh.running)
                    refresh.start();
            }
        }
    }

    Timer {
        id: refresh
        interval: 250
        onTriggered: overlay.lines = overlay.pendingLines.slice()
    }

    Text {
        id: journalText

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        text: overlay.lines.slice(-Math.ceil(parent.height / 11)).join("\n")
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        color: Qt.alpha(theme.mutedText, 0.23)
        font.family: theme.monoFont
        font.pixelSize: 8
        lineHeightMode: Text.FixedHeight
        lineHeight: 11
    }
}
