import "../shared"
import QtQuick
import Quickshell
import Quickshell.Io

Rectangle {
    id: statusPanel
    required property bool monitoring
    required property real contentTopMargin
    property var statusLines: []
    property string updateCount: "loading..."
    property bool refreshOnTap: true

    TapHandler {
        id: statusTap
        enabled: statusPanel.refreshOnTap
        onTapped: {
            updateCheckTimer.restart()
            statusTimer.restart()
        }
    }

    Process {
        id: updateCheck
        command: ["python3", Quickshell.env("HOME") + "/.config/quickshell/scripts/package-updates.py"]
        stdout: StdioCollector {
            onStreamFinished: statusPanel.updateCount = text.trim() || "unavailable"
        }
    }

    Timer {
        id: updateCheckTimer
        interval: 3600000
        running: statusPanel.monitoring
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!updateCheck.running) {
                statusPanel.updateCount = "loading...";
                updateCheck.running = true;
            }
        }
    }

    Theme { id: theme }

    Process {
        id: status
        command: [Quickshell.env("HOME") + "/.config/quickshell/scripts/wallpaper-status.sh"]
        running: statusPanel.monitoring
        stdout: StdioCollector {
            onStreamFinished: statusPanel.statusLines = text.trim().split("\n")
        }
    }

    Timer {
        id: statusTimer
        interval: 2000
        running: statusPanel.monitoring
        repeat: true
        onTriggered: status.running = true
    }
    visible: statusPanel.monitoring && statusPanel.statusLines.length > 0
    width: 300
    height: systemInfo.implicitHeight + 20
    radius: 14
    color: Qt.alpha(theme.background, 0.78)

    Column {
        id: systemInfo
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.topMargin: statusPanel.contentTopMargin
        anchors.bottomMargin: 10
        spacing: 4

        Repeater {
            model: statusPanel.statusLines.concat(["Updates available: " + statusPanel.updateCount])

            Text {
                required property int index
                required property string modelData

                width: systemInfo.width
                text: modelData
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: index === 0 ? theme.accent : theme.text
                font.family: theme.sansFont
                font.pixelSize: 13
            }
        }
    }
}
