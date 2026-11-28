//@ pragma IconTheme Adwaita
//@ pragma UseQApplication
//@ pragma RespectSystemStyle
import "desktop"
import "notifications"
import "popup"
import "services"
import Quickshell

Scope {
    Desktop { id: desktop }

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
