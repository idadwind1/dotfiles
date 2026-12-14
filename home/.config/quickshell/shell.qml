//@ pragma IconTheme Adwaita
//@ pragma UseQApplication
//@ pragma RespectSystemStyle
import QtQuick
import Quickshell.Wayland
import "shared"
import "desktop"
import "notifications"
import "popup"
import "services"
import Quickshell

Scope {
    PowerMenu {}
    Desktop { id: desktop }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: 12
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "media-corner"
            mask: Region {
                Region { item: edge }
                Region { item: corner }
            }
            Item {
                id: edge
                anchors { top: parent.top; left: parent.left; right: corner.left }
                height: 1
                HoverHandler { id: edgeHover }
                Timer {
                    interval: 500
                    running: edgeHover.hovered
                    onTriggered: island.present("workspaces", 0, edgeHover)
                }
            }
            MediaCorner {
                id: corner
                anchors { top: parent.top; right: parent.right }
                width: 12
                height: 12
                player: desktop.player
            }
        }
    }

    AdjustmentController {
        id: adjustments
        dnd: notifications.dnd
        onRequested: island.reveal()
    }

    NotificationService {
        id: notifications
        onToast: message => island.revealNotification(message)
        onWithdrawn: id => {
            if (island.mode === "notification" && island.notificationMessage?.id === id)
                island.visible = false;
        }
        onDndChangedByUser: {
            if (dnd && island.mode === "notification") island.visible = false;
            adjustments.reveal("dnd");
        }
    }

    SongChangeController {
        player: desktop.player
        onRequested: manual => island.revealMedia(manual)
        onCleared: island.clearMedia()
    }

    UniversalPopup {
        id: island
        percentage: adjustments.percentage
        showProgress: adjustments.showProgress
        dimProgress: adjustments.dimProgress
        label: adjustments.label
        iconSource: adjustments.iconSource
        onLevelRequested: percent => adjustments.setLevel(percent)
        onNotificationOpenRequested: message => notifications.openMessage(message)
        onNotificationDismissRequested: message => notifications.dismissMessage(message)
        onNotificationReplyRequested: (message, reply) => notifications.replyToMessage(message, reply)
    }
}
