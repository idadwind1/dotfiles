import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Wayland

Item {
    id: nowPlaying

    readonly property var player: Mpris.players.values.find(player => player.isPlaying)
        ?? Mpris.players.values.find(player => player.trackTitle.length > 0)
        ?? null

    readonly property real duration: player?.lengthSupported ? Math.max(0, player.length) : 0
    readonly property real elapsed: player?.positionSupported ? Math.max(0, player.position) : 0
    readonly property real progress: duration > 0 ? Math.min(1, elapsed / duration) : 0

    function timestamp(seconds) {
        const total = Math.floor(seconds);
        const hours = Math.floor(total / 3600);
        const minutes = Math.floor(total / 60) % 60;
        const secs = String(total % 60).padStart(2, "0");
        return hours > 0 ? hours + ":" + String(minutes).padStart(2, "0") + ":" + secs
                         : minutes + ":" + secs;
    }

    Timer {
        interval: 1000
        repeat: true
        running: nowPlaying.visible && (nowPlaying.player?.isPlaying ?? false)
        onTriggered: nowPlaying.player.positionChanged()
    }

    readonly property bool hovered: hover.hovered
    property bool keyboardNavigation: false
    property bool keyboardExpanded: false
    readonly property bool expanded: hovered || (keyboardNavigation && keyboardExpanded)
    property bool animateExpansion: false
    property bool showProgress: true
    property real cardOpacity: 0.78
    implicitWidth: 300
    implicitHeight: details.implicitHeight + 28

    Theme { id: theme }

    Rectangle {
        anchors.fill: parent
        HoverHandler { id: hover }
        radius: 14
        color: Qt.alpha(theme.background, nowPlaying.cardOpacity)

        Column {
            id: details
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 14
            spacing: 3

            Text {
                width: parent.width
                text: (nowPlaying.player?.isPlaying ? "Now playing" : "Paused")
                    + ": " + (nowPlaying.player?.identity ?? "")
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: theme.mutedFill
                font.family: theme.sansFont
                font.pixelSize: 12
            }

            Text {
                width: parent.width
                text: nowPlaying.player?.trackTitle || "Unknown track"
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: theme.accent
                font.family: theme.sansFont
                font.pixelSize: 18
            }

            Text {
                width: parent.width
                text: nowPlaying.player?.trackArtist ?? ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: theme.text
                font.family: theme.sansFont
                font.pixelSize: 13
            }
            Item {
                width: parent.width
                height: nowPlaying.expanded ? 188 : 0
                visible: height > 0
                clip: true
                WidgetExpansion on height {
                    enabled: nowPlaying.animateExpansion && settings.expansionDuration > 0
                }
                opacity: nowPlaying.expanded ? 1 : 0
                Behavior on opacity {
                    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 8
                    width: 180
                    height: 180
                    radius: 8
                    color: theme.track

                    Image {
                        id: albumArt
                        anchors.fill: parent
                        source: nowPlaying.player?.trackArtUrl ?? ""
                        asynchronous: true
                        fillMode: Image.PreserveAspectFit
                        sourceSize.width: 360
                        sourceSize.height: 360
                        visible: status === Image.Ready
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: albumArt.status !== Image.Ready
                        text: albumArt.status === Image.Loading ? "Loading artwork…" : "No album artwork"
                        color: theme.mutedFill
                        font.family: theme.sansFont
                        font.pixelSize: 13
                    }
                }
            }
            Item { width: 1; height: 4; visible: nowPlaying.showProgress }

            Item {
                width: parent.width
                visible: nowPlaying.showProgress
                id: progressBar
                height: nowPlaying.expanded || activeFocus ? 16 : 4
                activeFocusOnTab: nowPlaying.keyboardNavigation
                Keys.onLeftPressed: if (seek.enabled) nowPlaying.player.position = Math.max(0, nowPlaying.elapsed - 5)
                Keys.onRightPressed: if (seek.enabled) nowPlaying.player.position = Math.min(nowPlaying.duration, nowPlaying.elapsed + 5)
                Keys.onTabPressed: event => {
                    if (nowPlaying.keyboardExpanded) {
                        event.accepted = false;
                        return;
                    }
                    nowPlaying.keyboardExpanded = true;
                    for (let i = 0; i < playbackButtons.count; ++i) {
                        const button = playbackButtons.itemAt(i);
                        if (button && button.available) {
                            button.forceActiveFocus(Qt.TabFocusReason);
                            break;
                        }
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 4
                    radius: 2
                    color: progressBar.activeFocus ? theme.text : theme.track
                    Rectangle {
                        width: parent.width * nowPlaying.progress
                        height: parent.height
                        radius: parent.radius
                        color: theme.accent
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    id: seek
                    enabled: (hover.hovered || nowPlaying.keyboardNavigation) && (nowPlaying.player?.canSeek ?? false)
                        && (nowPlaying.player?.positionSupported ?? false) && nowPlaying.duration > 0
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        nowPlaying.player.position = Math.max(0, Math.min(1, mouse.x / width)) * nowPlaying.duration;
                    }
                }
            }

            Item {
                width: parent.width
                visible: nowPlaying.showProgress
                height: elapsedLabel.implicitHeight

                Text {
                    id: elapsedLabel
                    anchors.left: parent.left
                    text: nowPlaying.player?.positionSupported ? nowPlaying.timestamp(nowPlaying.elapsed) : "--:--"
                    color: theme.mutedFill
                    font.family: theme.monoFont
                    font.pixelSize: 11
                }

                Text {
                    anchors.right: parent.right
                    text: nowPlaying.duration > 0 ? nowPlaying.timestamp(nowPlaying.duration) : "--:--"
                    color: theme.mutedFill
                    font.family: theme.monoFont
                    font.pixelSize: 11
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: nowPlaying.expanded
                spacing: 12

                Repeater {
                    id: playbackButtons
                    model: ["previous", "togglePlaying", "next"]
                    Rectangle {
                        id: control
                        required property string modelData
                        readonly property bool available: modelData === "previous"
                            ? (nowPlaying.player?.canGoPrevious ?? false)
                            : modelData === "next" ? (nowPlaying.player?.canGoNext ?? false)
                            : (nowPlaying.player?.canTogglePlaying ?? false)
                        width: 36
                        height: 32
                        radius: 10
                        activeFocusOnTab: nowPlaying.keyboardNavigation && available
                        Keys.onReturnPressed: nowPlaying.player[modelData]()
                        Keys.onEnterPressed: nowPlaying.player[modelData]()
                        Keys.onSpacePressed: nowPlaying.player[modelData]()
                        border.width: activeFocus ? 1 : 0
                        border.color: theme.accent
                        color: buttonMouse.containsMouse && available ? theme.track : "transparent"
                        opacity: available ? 1 : 0.35
                        Text {
                            anchors.centerIn: parent
                            text: control.modelData === "previous" ? "󰒮"
                                : control.modelData === "next" ? "󰒭"
                                : nowPlaying.player?.isPlaying ? "󰏤" : "󰐊"
                            font.family: theme.monoFont
                            font.pixelSize: 22
                            color: theme.accent
                        }
                        MouseArea {
                            id: buttonMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: control.available
                            cursorShape: Qt.PointingHandCursor
                            onClicked: nowPlaying.player[control.modelData]()
                        }
                    }
                }
            }
        }
    }
}
