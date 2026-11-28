import "../shared"
import QtQuick
import QtQuick.Controls.Basic
import QtCore
import Quickshell

Rectangle {
    id: todo
    property bool expanded: false
    readonly property var tasks: {
        try {
            const value = JSON.parse(saved.tasksJson);
            return Array.isArray(value) ? value : [];
        } catch (error) {
            return [];
        }
    }

    width: 250
    height: (expanded ? content.implicitHeight : header.height) + 16
    clip: true
    WidgetExpansion on height {}
    radius: 14
    color: Qt.alpha(theme.background, 0.88)

    Theme { id: theme }
    Settings {
        id: saved
        location: "file://" + Quickshell.env("HOME") + "/.config/quickshell/desktop-todo.ini"
        property string tasksJson: "[]"
    }

    function addTask() {
        const title = entry.text.trim();
        if (!title) return;
        saved.tasksJson = JSON.stringify(tasks.concat([{ title: title, done: false }]));
        entry.clear();
        list.positionViewAtEnd();
    }

    component ActionButton: Button {
        id: button
        padding: 4
        display: AbstractButton.IconOnly
        icon.width: 16
        icon.height: 16
        icon.color: theme.accent
        background: Rectangle {
            radius: 6
            color: button.hovered ? theme.track : "transparent"
        }
    }

    Column {
        id: content
        x: 8
        y: 8
        width: parent.width - 16
        spacing: 5

        Item {
            id: header
            width: parent.width
            height: 28
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                text: "To-do: " + todo.tasks.filter(task => !task.done).length
                color: theme.text
                font.family: theme.sansFont
                font.pixelSize: 15
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    entry.focus = false;
                    todo.expanded = !todo.expanded;
                }
            }
            ActionButton {
                anchors.right: collapse.left
                width: 28
                height: parent.height
                visible: todo.expanded
                enabled: todo.tasks.some(task => task.done)
                opacity: enabled ? 1 : 0.4
                icon.name: "edit-clear-all-symbolic"
                Accessible.name: "Delete completed tasks"
                onClicked: saved.tasksJson = JSON.stringify(todo.tasks.filter(task => !task.done))
            }
            ActionButton {
                id: collapse
                anchors.right: parent.right
                width: 28
                height: parent.height
                icon.name: todo.expanded ? "pan-up-symbolic" : "pan-down-symbolic"
                Accessible.name: todo.expanded ? "Collapse to-do list" : "Expand to-do list"
                onClicked: {
                    entry.focus = false;
                    todo.expanded = !todo.expanded;
                }
            }
        }

        ListView {
            id: list
            visible: count > 0 && (todo.expanded || todo.height > header.height + 16)
            enabled: todo.expanded
            width: parent.width
            height: Math.min(count, 5) * 30
            clip: true
            model: todo.tasks
            delegate: Item {
                id: row
                required property int index
                required property var modelData
                width: list.width
                height: 30
                ActionButton {
                    id: check
                    width: 28
                    height: parent.height
                    icon.name: row.modelData.done ? "checkbox-checked-symbolic" : "checkbox-symbolic"
                    Accessible.name: row.modelData.done ? "Mark incomplete" : "Mark complete"
                    onClicked: saved.tasksJson = JSON.stringify(todo.tasks.map((task, i) =>
                        i === row.index ? { title: task.title, done: !task.done } : task))
                }
                Text {
                    anchors.left: check.right
                    anchors.right: remove.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.title
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: row.modelData.done ? theme.mutedText : theme.text
                    font.family: theme.sansFont
                    font.pixelSize: 14
                    font.strikeout: row.modelData.done
                }
                ActionButton {
                    id: remove
                    anchors.right: parent.right
                    width: 26
                    height: parent.height
                    icon.name: "edit-delete-symbolic"
                    Accessible.name: "Delete task"
                    onClicked: saved.tasksJson = JSON.stringify(todo.tasks.filter((_, i) => i !== row.index))
                }
            }
        }

        Item {
            visible: todo.expanded || todo.height > header.height + 16
            enabled: todo.expanded
            width: parent.width
            height: 32
            TextField {
                id: entry
                anchors.left: parent.left
                anchors.right: add.left
                anchors.rightMargin: 4
                height: parent.height
                placeholderText: "New task"
                color: theme.text
                placeholderTextColor: theme.mutedFill
                selectionColor: theme.accent
                font.family: theme.sansFont
                maximumLength: 200
                background: Rectangle { radius: 6; color: theme.track }
                onAccepted: todo.addTask()
            }
            ActionButton {
                id: add
                anchors.right: parent.right
                height: parent.height
                width: 28
                icon.name: "list-add-symbolic"
                Accessible.name: "Add task"
                onClicked: todo.addTask()
            }
        }
    }
}
