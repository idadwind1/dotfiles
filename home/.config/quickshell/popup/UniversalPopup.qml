import "../shared"
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// One surface owns placement, appearance, hover, transitions and dismissal.
PanelWindow {
    id: island
    property string mode: "adjustment"
    property var notificationMessage: null
    signal notificationOpenRequested(var message)
    signal notificationDismissRequested(var message)
    signal notificationReplyRequested(var message, string reply)
    property bool manualMedia: false
    readonly property bool keyboardPopup: mode === "tray" || (mode === "media" && manualMedia)
    property int dismissDelay: 2000
    property bool winDown: false
    readonly property bool switchTimeout: mode === "workspaces" && dismissDelay === 500
    property var heldSuperKeys: ({})
    readonly property bool workspaceHeld: Object.keys(heldSuperKeys).length > 0
    readonly property bool holdOpen: mode === "workspaces" && workspaceHeld
    property alias player: media.player
    property alias label: adjustment.label
    property alias iconSource: adjustment.iconSource
    property alias percentage: adjustment.percentage
    property alias showProgress: adjustment.showProgress
    property alias dimProgress: adjustment.dimProgress
    signal levelRequested(int percent)
    readonly property bool hovered: hover.hovered || (mode === "notification" && toast.editing) || (mode === "tray" && popupTray.menuOpen)

    property var previewEdge: null
    Timer {
        // Allow pointer focus to transfer between the edge and the popup surface.
        interval: 32
        running: island.visible && island.previewEdge !== null
            && !island.previewEdge.hovered && !island.hovered && !island.navigating && !island.holdOpen
        onTriggered: island.visible = false
    }

    function present(nextMode, timeout = nextMode === "media" ? 4000 : 2000, edge = null) {
        previewEdge = edge;
        const entering = !visible;
        const focusOnOpen = entering || mode !== nextMode || !keyboardPopup;
        dismiss.stop();
        dismissDelay = timeout;
        mode = nextMode;
        visible = true;
        if (keyboardPopup && focusOnOpen) card.forceActiveFocus();
        if (entering) enter.restart();
        dismiss.stop();
        if (!previewEdge && (switchTimeout || (!hovered && !navigating && !holdOpen))) dismiss.restart();
    }
    IpcHandler {
        target: "workspacePopup"
        function preview(): void {
            island.heldSuperKeys = ({});
            island.present("workspaces", 3000);
        }
        function winPressed(): void { island.winDown = true; }
        function switched(): void { island.present("workspaces", 500); }
        function hold(key: string): void {
            const keys = Object.assign({}, island.heldSuperKeys);
            keys[key] = true;
            island.heldSuperKeys = keys;
            island.present("workspaces");
        }
        function release(key: string): void {
            island.winDown = false;
            const wasHeld = island.workspaceHeld;
            const keys = Object.assign({}, island.heldSuperKeys);
            delete keys[key];
            island.heldSuperKeys = keys;
            if (!island.workspaceHeld && island.mode === "workspaces"
                    && (wasHeld || island.switchTimeout) && !(island.switchTimeout && dismiss.running)) {
                dismiss.stop();
                island.visible = false;
            }
        }
    }

    IpcHandler {
        target: "trayPopup"
        function showTray(): void {
            if (popupTray.hasItems) island.present("tray", 2000);
        }
    }

    function revealNotification(message) {
        toast.resetReply();
        notificationMessage = message;
        present("notification", 4500);
    }

    function reveal() { present("adjustment"); }
    function revealMedia(manual) {
        if (!player) return;
        manualMedia = manual || (visible && mode === "media" && manualMedia);
        if (manual) media.keyboardExpanded = false;
        present("media", manual ? 4000 : 1000);
        if (manual) card.forceActiveFocus();
    }
    function clearMedia() {
        if (mode === "media") visible = false;
    }
    readonly property bool navigating: {
        if (!keyboardPopup) return false;
        for (let item = card.Window.activeFocusItem; item; item = item.parent)
            if (item === media || item === popupTray) return true;
        return false;
    }
    onNavigatingChanged: if (navigating) dismiss.stop();
    onHoveredChanged: {
        if (previewEdge || switchTimeout) return;
        dismiss.stop();
        if (visible && !hovered && !navigating && !holdOpen) dismiss.restart();
    }

    anchors.top: true
    margins.top: previewEdge ? 0 : 8
    readonly property int targetWidth: mode === "workspaces" ? Math.min(688, (screen?.width ?? 1280) - 32)
        : mode === "notification" ? Math.min(370, (screen?.width ?? 800) - 32)
        : mode === "tray" ? popupTray.width
        : mode === "media" ? 300 : adjustment.implicitWidth
    readonly property int targetHeight: mode === "workspaces" ? workspaces.implicitHeight
        : mode === "notification" ? toast.implicitHeight
        : mode === "tray" ? popupTray.height
        : mode === "media" ? media.implicitHeight : adjustment.implicitHeight
    // Keep enough surface for both shapes while the card animates inside it.
    property int surfaceWidth: 0
    property int surfaceHeight: 0
    onTargetWidthChanged: if (visible) surfaceWidth = Math.max(surfaceWidth, targetWidth)
    onTargetHeightChanged: if (visible) surfaceHeight = Math.max(surfaceHeight, targetHeight)
    implicitWidth: Math.max(targetWidth, surfaceWidth)
    implicitHeight: Math.max(targetHeight, surfaceHeight)
    // Wayland input must follow the card as it changes shape.
    mask: Region {
        x: Math.floor(card.x)
        y: Math.floor(card.y)
        width: Math.ceil(card.width)
        height: Math.ceil(card.height)
    }
    visible: false
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: keyboardPopup ? WlrKeyboardFocus.Exclusive : toast.controlsVisible && toast.canReply
        ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    onVisibleChanged: {
        if (!visible) {
            previewEdge = null;
            toast.releaseFocus();
            surfaceWidth = 0;
            surfaceHeight = 0;
        } else {
            surfaceWidth = targetWidth;
            surfaceHeight = targetHeight;
        }
    }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "universal-popup"

    Theme { id: theme }


    Timer {
        id: dismiss
        interval: island.dismissDelay
        onTriggered: {
            if (island.switchTimeout ? !island.winDown : !island.hovered && !island.navigating && !island.holdOpen)
                island.visible = false;
        }
    }

    Rectangle {
        id: card
        Keys.onEscapePressed: island.visible = false
        Keys.onPressed: event => {
            if (island.keyboardPopup && (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab)) dismiss.stop();
        }
        anchors.horizontalCenter: parent.horizontalCenter
        width: island.targetWidth
        height: island.targetHeight
        clip: true
        WidgetExpansion on width { enabled: island.visible && settings.expansionDuration > 0 }
        WidgetExpansion on height { enabled: island.visible && settings.expansionDuration > 0 }
        WidgetExpansion on radius { enabled: island.visible && settings.expansionDuration > 0 }
        radius: island.mode === "adjustment" ? island.targetHeight / 2 : 16
        color: theme.background
        border.color: theme.accent
        HoverHandler { id: hover }

        NotificationContent {
            id: toast
            width: island.targetWidth
            height: implicitHeight
            visible: island.mode === "notification"
            hovered: hover.hovered
            message: island.notificationMessage
            onOpenRequested: message => island.notificationOpenRequested(message)
            onDismissRequested: message => island.notificationDismissRequested(message)
            onReplyRequested: (message, reply) => island.notificationReplyRequested(message, reply)
        }

        TrayIcons {
            id: popupTray
            keyboardNavigation: island.keyboardPopup
            panelWindow: island
            visible: island.mode === "tray" && hasItems
            color: "transparent"
        }

        WorkspaceContent {
            id: workspaces
            anchors.fill: parent
            visible: island.mode === "workspaces"
            onWorkspaceChanged: island.present("workspaces", 500)
        }
        AdjustmentContent {
            id: adjustment
            anchors.fill: parent
            visible: island.mode === "adjustment"
            onLevelRequested: percent => island.levelRequested(percent)
        }
        MediaCard {
            id: media
            anchors.fill: parent
            visible: island.mode === "media"
            keyboardNavigation: island.keyboardPopup
            cardOpacity: 0
            showProgress: island.manualMedia || island.hovered
        }
    }

    // Fade only when opening a previously hidden popup.
    NumberAnimation {
        id: enter
        target: card
        property: "opacity"
        from: 0
        to: 1
        duration: 120
    }
}
