import ".." as Config
import "../shared"
import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl as ControlsImpl
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: menu
    property bool opened: false
    Config.Settings { id: settings }
    Theme { id: theme }
    IpcHandler {
        target: "powerMenu"
        function toggle(): void { menu.opened = !menu.opened }
    }

    Variants {
        model: Quickshell.screens
        DimmedOverlayWindow {
            id: panel
            required property var modelData
            screen: modelData
            visible: menu.opened
            dimProgress: 0
            WlrLayershell.namespace: "power-menu"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            onVisibleChanged: {
                intro.stop()
                panel.dimProgress = 0
                actions.opacity = 0
                if (visible) {
                    background.forceActiveFocus()
                    intro.start()
                }
            }

            SequentialAnimation {
                id: intro
                NumberAnimation { target: panel; property: "dimProgress"; to: 1; duration: 200 }
                NumberAnimation { target: actions; property: "opacity"; to: 1; duration: 180 }
            }

            Item {
                id: background
                anchors.fill: parent
                Keys.onEscapePressed: menu.opened = false
                MouseArea { anchors.fill: parent; onClicked: menu.opened = false }

                Column {
                    id: actions
                    anchors.centerIn: parent
                    FontMetrics { id: labelMetrics; font.family: theme.sansFont }
                    readonly property real contentWidth: {
                        let width = cancel.implicitWidth
                        for (const action of settings.powerActions) {
                            // Side padding, icon, gap, and the label in its rendered font.
                            width = Math.max(width, 10 + 20 + 12 + Math.ceil(labelMetrics.advanceWidth(action.label)) + 10)
                        }
                        return width
                    }
                    width: Math.min(contentWidth, parent.width - 32)
                    spacing: 22
                    opacity: 0
                    enabled: opacity === 1
                    onEnabledChanged: {
                        if (!enabled || !panel.visible) return
                        list.currentIndex = list.count ? 0 : -1
                        if (list.count) list.forceActiveFocus()
                        else cancel.forceActiveFocus()
                    }

                    ListView {
                        id: list
                        width: parent.width
                        height: Math.max(0, Math.min(contentHeight, background.height - cancel.height - actions.spacing - 32))
                        clip: true
                        model: settings.powerActions
                        keyNavigationEnabled: true
                        keyNavigationWraps: true
                        KeyNavigation.tab: cancel
                        KeyNavigation.backtab: cancel
                        Keys.onReturnPressed: event => { if (!event.isAutoRepeat && currentItem) currentItem.activate() }
                        Keys.onEnterPressed: event => { if (!event.isAutoRepeat && currentItem) currentItem.activate() }

                        delegate: Rectangle {
                            id: option
                            required property var modelData
                            width: list.width
                            height: 42
                            radius: 6
                            color: pointer.containsMouse || (list.activeFocus && ListView.isCurrentItem)
                                ? theme.track : "transparent"
                            Accessible.role: Accessible.ListItem
                            Accessible.name: modelData.label
                            function activate() {
                                if (!menu.opened || !actions.enabled) return
                                menu.opened = false
                                Quickshell.execDetached(modelData.command)
                            }
                            ControlsImpl.IconImage {
                                id: icon
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: 20
                                height: 20
                                name: option.modelData.icon
                                color: theme.accent
                            }
                            Text {
                                anchors.left: icon.right
                                anchors.leftMargin: 12
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                text: option.modelData.label
                                color: theme.text
                                font.family: theme.sansFont
                                elide: Text.ElideRight
                            }
                            MouseArea {
                                id: pointer
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: option.activate()
                            }
                        }
                    }

                    Button {
                        id: cancel
                        text: "Cancel"
                        width: actions.width
                        height: 36
                        font.family: theme.sansFont
                        palette.buttonText: theme.text
                        KeyNavigation.tab: list.count ? list : cancel
                        KeyNavigation.backtab: list.count ? list : cancel
                        Keys.onReturnPressed: menu.opened = false
                        Keys.onEnterPressed: menu.opened = false
                        onClicked: menu.opened = false
                        background: Rectangle {
                            radius: 8
                            color: cancel.hovered ? theme.track : theme.background
                            border.width: cancel.activeFocus ? 2 : 1
                            border.color: cancel.activeFocus ? theme.accent : theme.track
                        }
                    }
                }
            }
        }
    }
}
