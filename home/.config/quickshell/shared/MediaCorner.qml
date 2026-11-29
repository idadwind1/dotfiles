import QtQuick
import Quickshell

MouseArea {
    required property var player
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton && player?.canGoNext)
            player.next()
        else if (mouse.button === Qt.LeftButton && player?.canGoPrevious)
            player.previous()
    }
    property real wheelRemainder: 0
    onWheel: event => {
        wheelRemainder += event.angleDelta.y
        const steps = Math.trunc(wheelRemainder / 120)
        if (steps) {
            wheelRemainder -= steps * 120
            Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@",
                (Math.abs(steps) * 5) + (steps > 0 ? "%+" : "%-")])
        }
    }
}
