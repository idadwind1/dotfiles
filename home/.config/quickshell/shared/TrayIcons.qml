import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray

Rectangle {
    id: tray
    required property var panelWindow
    readonly property bool hasItems: icons.count > 0
    readonly property bool menuOpen: trayMenu.visible
    property bool keyboardNavigation: false
    property int maxWidth: 320

    visible: hasItems
    width: Math.min(maxWidth, Math.max(48, icons.count * 34 + 12))
    height: row.implicitHeight + 12
    radius: 14
    color: Qt.alpha(theme.background, 0.78)

    Theme { id: theme }
    QsMenuAnchor {
        id: trayMenu
        anchor.window: tray.panelWindow
    }
    FileView {
        id: keyboardSvg
        path: "/usr/share/icons/Adwaita/symbolic/devices/input-keyboard-symbolic.svg"
    }

    Flow {
        id: row
        x: 6
        y: 6
        width: tray.width - 12
        Repeater {
            id: icons
            model: SystemTray.items
            Rectangle {
                id: button
                required property var modelData
                width: 34
                height: 34
                radius: 8
                color: pointer.containsMouse ? theme.track : "transparent"

                activeFocusOnTab: tray.keyboardNavigation
                border.width: activeFocus ? 1 : 0
                border.color: theme.accent
                Keys.onReturnPressed: activate(Qt.LeftButton)
                Keys.onEnterPressed: activate(Qt.LeftButton)
                Keys.onSpacePressed: activate(Qt.LeftButton)
                Keys.onMenuPressed: activate(Qt.RightButton)
                function activate(mouseButton) {
                    const item = button.modelData;
                    if (mouseButton === Qt.RightButton || (mouseButton === Qt.LeftButton && item.onlyMenu)) {
                        if (item.hasMenu) {
                            trayMenu.anchor.item = button;
                            trayMenu.anchor.rect.y = button.height;
                            trayMenu.menu = item.menu;
                            trayMenu.open();
                        }
                    } else if (mouseButton === Qt.MiddleButton) {
                        item.secondaryActivate();
                    } else {
                        item.activate();
                    }
                }

                Image {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    fillMode: Image.PreserveAspectFit
                    source: {
                        const icon = button.modelData.icon;
                        if (button.modelData.id !== "Fcitx" || !icon.toString().endsWith("/input-keyboard-symbolic"))
                            return icon;
                        const svg = keyboardSvg.text();
                        if (!svg) return icon;
                        return "data:image/svg+xml," + encodeURIComponent(
                            svg.replace(/fill="[^"]+"/g, 'fill="' + theme.text + '"'));
                    }
                }

                MouseArea {
                    id: pointer
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        button.activate(mouse.button);
                    }
                    onWheel: wheel => {
                        const horizontal = Math.abs(wheel.angleDelta.x) > Math.abs(wheel.angleDelta.y);
                        button.modelData.scroll(horizontal ? wheel.angleDelta.x : wheel.angleDelta.y, horizontal);
                    }
                }
            }
        }
    }
}
