import "../shared"
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: center
    required property var messages
    property bool dnd: false
    signal openRequested(var message)
    signal dismissRequested(var message)
    signal dismissAppRequested(string appKey)
    signal dismissContactRequested(string appKey, string contact)
    property string selectedApp: ""
    property real appCenterX: width / 2
    property string selectedContact: ""
    readonly property var apps: {
        const groups = new Map();
        for (const message of messages)
            if (!groups.has(message.appKey)) groups.set(message.appKey, message);
        return Array.from(groups.values());
    }
    readonly property var appMessages: messages.filter(message => message.appKey === selectedApp)
    readonly property var contactMessages: appMessages
        .filter(message => message.contact === selectedContact).reverse()
    onMessagesChanged: {
        if (selectedApp && !messages.some(message => message.appKey === selectedApp)) {
            selectedApp = "";
            selectedContact = "";
        } else if (selectedContact && !messages.some(message =>
            message.appKey === selectedApp && message.contact === selectedContact)) {
            selectedContact = "";
        }
    }
    readonly property var contacts: {
        const byName = new Map();
        for (const message of appMessages) {
            const previous = byName.get(message.contact);
            if (!previous || (!previous.avatar && message.avatar))
                byName.set(message.contact, { name: message.contact, avatar: message.avatar });
        }
        return Array.from(byName.values());
    }

    visible: false
    onVisibleChanged: {
        if (!visible) {
            selectedApp = "";
            selectedContact = "";
        } else {
            backdrop.forceActiveFocus();
        }
    }
    anchors { top: true; bottom: true; left: true; right: true }
    color: "#88000000"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "notification-center"

    Theme { id: theme }

    component LabelText: Text {
        color: theme.text
        font.family: theme.sansFont
        font.pixelSize: 14
        textFormat: Text.PlainText
    }

    MouseArea {
        id: backdrop
        anchors.fill: parent
        Keys.onEscapePressed: center.visible = false
        onClicked: center.visible = false
    }

    // Brief grace periods let the pointer cross into an adjacent pane.
    Timer {
        id: appExit
        interval: 180
        onTriggered: {
            if (!appList.activeFocus && !contactList.activeFocus && !messageList.activeFocus && !appHover.hovered && !cardHover.hovered) {
                center.selectedApp = "";
                center.selectedContact = "";
            }
        }
    }
    Timer {
        id: contactExit
        interval: 180
        onTriggered: {
            if (!contactList.activeFocus && !messageList.activeFocus && !messageHover.hovered) center.selectedContact = "";
        }
    }

    LabelText {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: appList.top
        anchors.bottomMargin: 10
        visible: center.dnd
        text: "Do Not Disturb on"
        color: theme.accent
    }

    ListView {
        id: appList
        activeFocusOnTab: visible && count > 0
        keyNavigationEnabled: activeFocus
        Keys.onEscapePressed: center.visible = false
        Keys.onDeletePressed: if (currentItem) center.dismissAppRequested(currentItem.modelData.appKey)
        onActiveFocusChanged: if (activeFocus && currentItem) currentItem.select()
        onCurrentItemChanged: if (activeFocus && currentItem) currentItem.select()
        HoverHandler { id: appHover; onHoveredChanged: { if (!hovered) appExit.restart(); } }
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(12, Math.round(parent.height / 2 - 112))
        width: Math.min(parent.width - 24, count * 52)
        height: 62
        orientation: ListView.Horizontal
        clip: true
        model: center.apps
        delegate: Rectangle {
            id: appRow
            border.width: appList.activeFocus && ListView.isCurrentItem ? 1 : 0
            border.color: theme.accent
            required property var modelData
            width: 52
            height: 62
            radius: 10
            color: center.selectedApp === modelData.appKey ? theme.track : "transparent"
            readonly property int unread: center.messages.filter(message =>
                message.appKey === modelData.appKey && message.unread).length
            Accessible.name: modelData.app
            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 5
                width: 34
                height: 34
                fillMode: Image.PreserveAspectFit
                source: appRow.modelData.icon || Quickshell.iconPath("dialog-information-symbolic")
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 42
                visible: appRow.unread > 0
                height: 16
                width: Math.max(height, badge.implicitWidth + 8)
                radius: 8
                color: theme.accent
                LabelText {
                    id: badge
                    anchors.centerIn: parent
                    text: appRow.unread
                    color: theme.background
                    font.pixelSize: 11
                }
            }
            function select() {
                if (center.selectedApp === modelData.appKey) return;
                center.appCenterX = mapToItem(null, width / 2, 0).x;
                center.selectedApp = modelData.appKey;
                center.selectedContact = "";
            }
            HoverHandler { onHoveredChanged: { if (hovered) appRow.select(); } }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                preventStealing: true
                onClicked: center.dismissAppRequested(appRow.modelData.appKey)
            }
        }
    }

    LabelText {
        anchors.centerIn: parent
        visible: appList.count === 0
        text: "No notifications"
    }

    Rectangle {
        id: card
        HoverHandler { id: cardHover; onHoveredChanged: { if (!hovered) appExit.restart(); } }
        clip: true
        readonly property bool expanded: center.selectedApp !== ""
        readonly property real expandedWidth: Math.min(570, parent.width - x - 12)
        visible: height > 0
        enabled: expanded
        x: Math.max(12, Math.min(center.appCenterX - 88, parent.width - 582))
        y: appList.y + appList.height + 10
        width: center.contactMessages.length ? expandedWidth : Math.min(expandedWidth, 180)
        WidgetExpansion on width {}
        height: !expanded ? 0 : Math.max(0, Math.min(320, parent.height - y - 16,
            panes.y + 8 + Math.max(contactList.count * 38,
                messageList.visible ? messageList.contentHeight : 0)))
        WidgetExpansion on height {}
        radius: 18
        color: theme.background
        border.color: theme.accent
        focus: true
        MouseArea { anchors.fill: parent }
        Keys.onEscapePressed: center.visible = false

        LabelText {
            x: 12
            y: 12
            text: "Notifications"
            color: theme.accent
        }
        Row {
            id: panes
            x: 10
            y: 38
            width: parent.width - 20
            height: Math.max(0, parent.height - y - 8)
            spacing: 10

            ListView {
                id: contactList
                activeFocusOnTab: visible && count > 0
                keyNavigationEnabled: activeFocus
                Keys.onEscapePressed: center.visible = false
                Keys.onDeletePressed: if (currentItem) center.dismissContactRequested(center.selectedApp, currentItem.modelData.name)
                onActiveFocusChanged: if (activeFocus && currentItem) center.selectedContact = currentItem.modelData.name
                onCurrentItemChanged: if (activeFocus && currentItem) center.selectedContact = currentItem.modelData.name
                visible: center.selectedApp !== ""
                width: 160
                height: parent.height
                clip: true
                model: center.contacts
                delegate: Rectangle {
                    id: contactRow
                    border.width: contactList.activeFocus && ListView.isCurrentItem ? 1 : 0
                    border.color: theme.accent
                    required property var modelData
                    width: contactList.width
                    height: 38
                    radius: 7
                    color: center.selectedContact === modelData.name ? theme.track : "transparent"
                    Rectangle {
                        id: avatar
                        x: 6
                        anchors.verticalCenter: parent.verticalCenter
                        width: 26
                        height: 26
                        radius: 13
                        color: theme.background
                        Image {
                            id: photo
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectFit
                            source: contactRow.modelData.avatar || ""
                        }
                        LabelText {
                            anchors.centerIn: parent
                            visible: photo.status !== Image.Ready
                            text: contactRow.modelData.name.slice(0, 1)
                            color: theme.accent
                        }
                    }
                    LabelText {
                        anchors.left: avatar.right
                        anchors.leftMargin: 7
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: contactRow.modelData.name
                        elide: Text.ElideRight
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        preventStealing: true
                        onClicked: center.dismissContactRequested(center.selectedApp, contactRow.modelData.name)
                    }
                    HoverHandler {
                        onHoveredChanged: {
                            if (hovered) {
                                contactExit.stop();
                                center.selectedContact = contactRow.modelData.name;
                            } else if (center.selectedContact === contactRow.modelData.name) {
                                contactExit.restart();
                            }
                        }
                    }
                }
            }

            ListView {
                id: messageList
                activeFocusOnTab: visible && count > 0
                keyNavigationEnabled: activeFocus
                Keys.onEscapePressed: center.visible = false
                Keys.onDeletePressed: if (currentItem) center.dismissRequested(currentItem.modelData)
                Keys.onReturnPressed: if (currentItem) center.openRequested(currentItem.modelData)
                Keys.onEnterPressed: if (currentItem) center.openRequested(currentItem.modelData)
                HoverHandler {
                    id: messageHover
                    onHoveredChanged: {
                        if (hovered) contactExit.stop();
                        else contactExit.restart();
                    }
                }
                visible: center.contactMessages.length > 0
                // Lay messages out at their final width as the card reveals them.
                width: Math.max(0, card.expandedWidth - 20 - contactList.width - panes.spacing)
                height: parent.height
                clip: true
                spacing: 4
                model: center.contactMessages
                delegate: Item {
                    id: messageRow
                    required property var modelData
                    width: messageList.width
                    height: messageContent.implicitHeight + 14
                    Rectangle {
                        anchors.fill: parent
                        radius: 6
                        border.width: messageList.activeFocus && messageRow.ListView.isCurrentItem ? 1 : 0
                        border.color: theme.accent
                        color: messagePointer.containsMouse ? theme.track : "transparent"
                    }
                    MouseArea {
                        id: messagePointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        preventStealing: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton)
                                center.dismissRequested(messageRow.modelData);
                            else
                                center.openRequested(messageRow.modelData);
                        }
                    }
                    Column {
                        id: messageContent
                        x: 10
                        y: 7
                        width: Math.max(0, parent.width - stamp.width - 24)
                        spacing: 3
                        LabelText {
                            width: parent.width
                            text: messageRow.modelData.body.trim() || "No message preview"
                            color: messageRow.modelData.body.trim() ? theme.text : theme.mutedFill
                            wrapMode: Text.Wrap
                        }
                    }
                    LabelText {
                        id: stamp
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        y: 7
                        text: Qt.formatDateTime(new Date(messageRow.modelData.time), "MMM d HH:mm")
                        color: theme.mutedFill
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
