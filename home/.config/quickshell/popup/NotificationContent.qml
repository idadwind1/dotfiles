import "../shared"
import QtQuick
import QtQuick.Controls.Basic

Item {
    id: toast
    required property var message
    required property bool hovered
    readonly property bool editing: replyField.activeFocus
    readonly property bool controlsVisible: visible && (hovered || editing)
    readonly property bool canReply: message?.notification?.hasInlineReply ?? false
    signal openRequested(var message)
    signal dismissRequested(var message)
    signal replyRequested(var message, string reply)
    implicitHeight: toastText.implicitHeight + 28 + (controlsVisible ? toastControls.implicitHeight + 8 : 0)
    Theme { id: theme }

    Component {
        id: actionButton
        Button {
            id: button
            text: parent.label
            onClicked: parent.triggered()
            padding: 6
            contentItem: Text {
                text: button.text
                color: theme.accent
                font.family: theme.sansFont
                horizontalAlignment: Text.AlignHCenter
            }
            background: Rectangle {
                radius: 6
                color: button.hovered ? theme.track : Qt.alpha(theme.track, 0.5)
            }
        }
    }

    function resetReply() {
        replyField.focus = false;
        replyField.clear();
    }
    function releaseFocus() { replyField.focus = false; }

    Image {
        id: toastIcon
        x: 14
        y: 14
        width: 24
        height: 24
        source: toast.message?.avatar || toast.message?.icon || ""
        fillMode: Image.PreserveAspectFit
    }
    Column {
        id: toastText
        x: 49
        y: 14
        width: parent.width - x - 14
        spacing: 3
        Repeater {
            model: [toast.message?.app ?? "",
                toast.message?.summary ?? "",
                toast.message?.body ?? ""]
            Text {
                required property string modelData
                required property int index
                width: toastText.width
                visible: modelData.length > 0
                text: modelData
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: index === 2 ? 3 : 1
                elide: Text.ElideRight
                color: index === 0 ? theme.accent : theme.text
                font.family: theme.sansFont
                font.pixelSize: index === 0 ? 12 : 15
            }
        }
    }
    Column {
        id: toastControls
        visible: toast.controlsVisible
        anchors.top: toastText.bottom
        anchors.topMargin: 8
        x: 14
        width: parent.width - 28
        spacing: 6

        Row {
            width: parent.width
            readonly property real buttonWidth: (width - spacing) / 2
            spacing: 6
            Loader {
                sourceComponent: actionButton
                width: parent.buttonWidth
                readonly property string label: "Open"
                function triggered() { toast.openRequested(toast.message) }
            }
            Loader {
                sourceComponent: actionButton
                width: parent.buttonWidth
                readonly property string label: "Dismiss"
                function triggered() { toast.dismissRequested(toast.message) }
            }
        }

        Row {
            visible: toast.canReply
            width: parent.width
            spacing: 6
            TextField {
                id: replyField
                width: parent.width - submit.width - parent.spacing
                height: submit.height
                color: theme.text
                placeholderTextColor: theme.mutedFill
                font.family: theme.sansFont
                placeholderText: toast.message?.notification?.inlineReplyPlaceholder || "Reply"
                background: Rectangle { radius: 6; color: theme.track }
                function submitReply() {
                    const reply = text.trim();
                    if (reply && toast.canReply)
                        toast.replyRequested(toast.message, reply);
                }
                onAccepted: submitReply()
            }
            Loader {
                sourceComponent: actionButton
                id: submit
                readonly property string label: "Send"
                enabled: replyField.text.trim().length > 0
                opacity: enabled ? 1 : 0.5
                function triggered() { replyField.submitReply() }
            }
        }
    }
}
