import ".." as Config
import "../shared"
import QtQuick
import Quickshell
import Quickshell.Hyprland

Item {
    id: overview
    readonly property Config.Settings settings: Config.Settings {}
    signal workspaceChanged()
    property bool ready: false
    property int currentWorkspace: 1
    readonly property int groupStart: Math.floor((Math.max(1, currentWorkspace) - 1) / 10) * 10 + 1
    implicitWidth: 688
    implicitHeight: workspaceRow.implicitHeight + 16

    Theme { id: theme }
    function syncWorkspace() {
        const id = Hyprland.focusedWorkspace?.id ?? 0;
        if (id > 0 && id !== currentWorkspace) {
            currentWorkspace = id;
            if (ready) workspaceChanged();
        }
    }
    Component.onCompleted: {
        syncWorkspace();
        ready = true;
    }
    // Refresh client metadata once when the overview opens for XWayland windows.
    onVisibleChanged: {
        if (visible) Hyprland.refreshToplevels();
    }

    Connections {
        target: Hyprland
        function onFocusedWorkspaceChanged() { overview.syncWorkspace(); }
    }

    Row {
        id: workspaceRow
        x: 12
        y: 8
        spacing: 6
        Repeater {
            model: 10
            Rectangle {
                id: desktop
                required property int index
                readonly property int workspaceId: overview.groupStart + index
                readonly property bool active: workspaceId === overview.currentWorkspace
                readonly property var workspace: Hyprland.workspaces.values.find(w => w.id === workspaceId) ?? null
                readonly property var windows: workspace?.toplevels.values ?? []
                width: (overview.width - 24 - 54) / 10
                height: Math.max(48, appGrid.implicitHeight + 26)
                radius: 10
                color: active ? Qt.alpha(theme.accent, 0.22) : Qt.alpha(theme.track, 0.3)
                border.width: active ? 1 : 0
                border.color: theme.accent

                Text {
                    anchors.top: parent.top
                    anchors.topMargin: 3
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: overview.settings.displayDigits(desktop.workspaceId)
                    color: desktop.active ? theme.accent : theme.mutedFill
                    font.family: theme.monoFont
                    font.pixelSize: 12
                    font.bold: desktop.active
                }
                Grid {
                    id: appGrid
                    anchors.top: parent.top
                    anchors.topMargin: 22
                    anchors.horizontalCenter: parent.horizontalCenter
                    columns: 2
                    spacing: 4
                    Repeater {
                        model: desktop.windows
                        Item {
                            id: app
                            required property var modelData
                            readonly property string appClass: {
                                const info = modelData.lastIpcObject;
                                return modelData.wayland?.appId?.trim() || info?.class?.trim() || info?.initialClass?.trim() || "";
                            }
                            readonly property var entry: {
                                if (!appClass) return null;
                                const name = appClass.toLowerCase();
                                return DesktopEntries.byId(appClass)
                                    ?? DesktopEntries.applications.values.find(entry =>
                                        entry.id.toLowerCase() === name
                                        || (entry.startupClass ?? "").toLowerCase() === name)
                                    ?? null;
                            }
                            width: 22
                            height: 22
                            Image {
                                id: appIcon
                                anchors.fill: parent
                                source: app.appClass ? Quickshell.iconPath(app.entry?.icon || app.appClass, true) : ""
                                sourceSize.width: 44
                                sourceSize.height: 44
                                fillMode: Image.PreserveAspectFit
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: appIcon.status !== Image.Ready
                                text: (app.appClass || "?").slice(0, 1).toUpperCase()
                                color: theme.text
                                font.family: theme.monoFont
                                font.pixelSize: 14
                            }
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (desktop.workspace) desktop.workspace.activate();
                        else Hyprland.dispatch("hl.dsp.focus({ workspace = " + desktop.workspaceId + " })");
                    }
                }
            }
        }
    }
}
