import QtQuick
import QtCore
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Notifications

Scope {
    id: service
    property alias dnd: preferences.dnd
    property var history: []
    signal toast(var message)
    signal withdrawn(int notificationId)
    signal dndChangedByUser()

    Settings {
        id: preferences
        location: Qt.resolvedUrl("../notification-settings.ini")
        property bool dnd: false
    }
    function iconFor(n) {
        const entry = n.desktopEntry ? DesktopEntries.byId(n.desktopEntry) : null;
        const icon = n.appIcon || entry?.icon || "";
        if (icon.startsWith("file:") || icon.startsWith("image:")) return icon;
        if (icon.startsWith("/")) return "file://" + icon;
        return Quickshell.iconPath(icon || "dialog-information-symbolic", true);
    }
    function openMessage(message) {
        const action = message.notification?.actions.find(action => action.identifier === "default")
            ?? message.notification?.actions.find(action => /^(open|view|show)( |$)/i.test(action.text));
        if (action) {
            action.invoke();
        } else {
            const normalize = name => (name || "").toLowerCase().replace(/\.desktop$/, "");
            const names = [normalize(message.appKey), normalize(message.app)].filter(Boolean);
            const window = Hyprland.toplevels.values.find(window => {
                const info = window.lastIpcObject;
                return [info?.class, info?.initialClass, window.wayland?.appId]
                    .some(name => names.includes(normalize(name)));
            });
            if (!window) return;
            const address = window.address.replace(/^0x/i, "");
            if (!/^[a-f0-9]+$/i.test(address)) return;
            if (Hyprland.usingLua) {
                Hyprland.dispatch('hl.dsp.focus({ window = "address:0x' + address + '" })');
            } else {
                Hyprland.dispatch("focuswindow address:0x" + address);
            }
        }
        dismissMessage(message);
        center.visible = false;
    }

    function replyToMessage(message, reply) {
        const notification = message.notification;
        if (!notification?.hasInlineReply || !reply.trim()) return;
        notification.sendInlineReply(reply.trim());
        dismissMessage(message);
    }

    function dismissMessages(messages) {
        const ids = new Set(messages.map(message => message.id));
        history = history.filter(item => !ids.has(item.id));
        for (const message of messages) {
            message.notification?.dismiss();
            withdrawn(message.id);
        }
    }

    function dismissMessage(message) {
        dismissMessages([message]);
    }

    NotificationServer {
        keepOnReload: false
        bodySupported: true
        actionsSupported: true
        inlineReplySupported: true
        imageSupported: true
        onNotification: n => {
            const message = {
                id: n.id,
                avatar: n.image || "",
                app: n.appName || "Unknown app",
                appKey: n.desktopEntry || n.appName || "unknown",
                icon: service.iconFor(n),
                contact: n.summary.trim() || "General",
                summary: n.summary,
                body: n.body,
                time: Date.now(),
                unread: true,
                notification: n.transient ? null : n
            };
            if (!n.transient) {
                if (!n.tracked) {
                    const id = n.id;
                    n.tracked = true;
                    n.closed.connect(reason => {
                        if (reason !== NotificationCloseReason.CloseRequested) return;
                        service.history = service.history.filter(item => item.id !== id);
                        service.withdrawn(id);
                    });
                };
                const history = [message].concat(service.history.filter(item => item.id !== message.id));
                service.history = history.slice(0, 200);
                for (const old of history.slice(200)) old.notification?.expire();
            }
            if (!service.dnd) service.toast(message);
        }
    }
    NotificationCenter {
        id: center
        messages: service.history
        dnd: service.dnd
        onOpenRequested: message => service.openMessage(message)
        onDismissRequested: message => service.dismissMessage(message)
        onDismissAppRequested: appKey => {
            service.dismissMessages(service.history.filter(message => message.appKey === appKey));
        }
        onDismissContactRequested: (appKey, contact) => service.dismissMessages(
            service.history.filter(message => message.appKey === appKey && message.contact === contact))
    }
    IpcHandler {
        target: "notifications"
        function toggleCenter(): void { center.visible = !center.visible; }
        function toggleDnd(): void {
            service.dnd = !service.dnd;
            service.dndChangedByUser();
        }
    }
}
