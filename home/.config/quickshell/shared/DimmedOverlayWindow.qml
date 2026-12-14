import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    property real dimProgress: 1
    anchors { top: true; bottom: true; left: true; right: true }
    color: Qt.rgba(0, 0, 0, (136 / 255) * dimProgress)
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
}
