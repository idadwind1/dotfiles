import ".." as UserConfig
import "../shared"
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

DesktopLayerWindow {
    id: desktop
    readonly property UserConfig.Settings settings: UserConfig.Settings {}
    readonly property var player: nowPlaying.player

    property bool widgetsShown: true

    IpcHandler {
        target: "desktop"
        function toggleWidgets(): bool {
            desktop.widgetsShown = !desktop.widgetsShown;
            return desktop.widgetsShown;
        }
    }

    anchors.top: true
    anchors.left: true
    anchors.right: true
    anchors.bottom: true
    mask: Region {
        WidgetRegion { widget: nowPlaying }
        WidgetRegion { widget: clockPanel }
        WidgetRegion { widget: todo }
        WidgetRegion { widget: tray }
        WidgetRegion { widget: statusPanel }
    }
    WlrLayershell.keyboardFocus: desktop.widgetsShown && todo.visible && todo.expanded ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    WlrLayershell.namespace: "wallpaper-overlay"

    readonly property real statusBottom: statusPanel.visible ? statusPanel.y + statusPanel.height : 8

    readonly property real mediaBottom: nowPlaying.visible ? nowPlaying.y + nowPlaying.height : statusBottom

    Item {
        anchors.fill: parent
        opacity: desktop.widgetsShown ? 1 : 0
        enabled: desktop.widgetsShown

        Behavior on opacity {
            NumberAnimation { duration: 200; easing.type: Easing.InOutQuad }
        }

        Loader {
            active: desktop.settings.desktop.log.enabled
            anchors { top: parent.top; bottom: parent.bottom; left: parent.left }
            width: Math.round(parent.width * 0.72)
            sourceComponent: DesktopLog {}
        }

        Loader {
            active: desktop.settings.desktop.visualizer.enabled
            anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
            height: 180
            sourceComponent: AudioVisualizer {}
        }

        DesktopClock {
            id: clockPanel
            visible: desktop.settings.desktop.clock.enabled
            showTimeZones: desktop.settings.desktop.clock.showTimeZones
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
        }

        TrayIcons {
            id: tray
            visible: desktop.settings.desktop.tray.enabled && hasItems
            panelWindow: desktop
            anchors.top: clockPanel.visible ? clockPanel.bottom : parent.top
            anchors.topMargin: clockPanel.visible ? 10 : 20
            anchors.left: clockPanel.left
        }

        DesktopTodo {
            id: todo
            visible: desktop.settings.desktop.todo.enabled
            anchors.top: tray.visible ? tray.bottom : clockPanel.visible ? clockPanel.bottom : parent.top
            anchors.topMargin: clockPanel.visible ? 10 : 20
            anchors.left: clockPanel.left
        }

        SystemStatus {
            id: statusPanel
            monitoring: desktop.settings.desktop.systemStatus.enabled
            contentTopMargin: clockPanel.visible ? 10 : 20
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 20
        }

        MediaCard {
            id: nowPlaying
            animateExpansion: true
            visible: desktop.settings.desktop.nowPlaying.enabled && player !== null
            anchors.right: statusPanel.right
            y: desktop.statusBottom + 12
        }

        Loader {
            id: performance
            active: desktop.settings.desktop.performance.enabled
            anchors.right: statusPanel.right
            y: desktop.mediaBottom + 12
            sourceComponent: PerformanceMonitor {}
        }
    }
}
