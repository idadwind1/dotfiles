import "../shared"
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: popup

    property string label
    property url iconSource
    property int percentage
    property bool showProgress: true
    property bool dimProgress: false
    signal levelRequested(int percent)

    implicitWidth: showProgress ? 220 : Math.max(220, statusLabel.implicitWidth + 50)
    implicitHeight: 40

    Theme { id: theme }

    FileView {
        id: iconFile
        path: popup.iconSource.toString()
    }

    FontMetrics {
        id: labelMetrics
        font.family: theme.sansFont
        font.weight: Font.Medium
        font.pixelSize: 13
    }

    Item {
        anchors.fill: parent
        clip: true

        Rectangle {
            id: card
            width: parent.width
            height: parent.height
            radius: height / 2
            color: "transparent"

            Item {
                x: popup.showProgress ? 14 : Math.round((card.width - width) / 2)
                width: statusIcon.width + 6 + statusLabel.implicitWidth
                height: parent.height

                Image {
                    id: statusIcon
                    width: 16
                    height: 16
                    anchors.verticalCenter: parent.verticalCenter
                    source: {
                        const svg = iconFile.text();
                        if (!svg)
                            return "";
                        const tinted = svg.replace(/\sfill="#[0-9a-f]+"/gi, "").replace("<svg ", '<svg fill="' + theme.accent + '" ');
                        return "data:image/svg+xml," + encodeURIComponent(tinted);
                    }
                }

                Text {
                    id: statusLabel
                    anchors.left: statusIcon.right
                    anchors.leftMargin: 6
                    y: Math.round((card.height + labelMetrics.ascent - labelMetrics.descent) / 2 - baselineOffset)
                    text: popup.label
                    color: theme.accent
                    font: labelMetrics.font
                }
            }

            Rectangle {
                id: track
                visible: popup.showProgress
                anchors.left: parent.left
                anchors.leftMargin: 74
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                height: 6
                radius: height / 2
                color: theme.track

                Rectangle {
                    width: track.width * Math.max(0, Math.min(1, popup.percentage / 100))
                    height: parent.height
                    radius: height / 2
                    color: popup.dimProgress ? theme.mutedFill : theme.accent
                    Behavior on width { NumberAnimation { duration: 100 } }
                }
            }

            MouseArea {
                visible: popup.showProgress
                anchors.left: track.left
                anchors.right: track.right
                anchors.verticalCenter: track.verticalCenter
                height: card.height - 4
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => popup.levelRequested(Math.round(100 * mouse.x / width))
            }
        }
    }

}
