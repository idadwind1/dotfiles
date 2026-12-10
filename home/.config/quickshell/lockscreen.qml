pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import Quickshell.Services.Pam
import "." as UserConfig
import "desktop"
import "shared"

ShellRoot {
    id: root
    property string status: ""
    readonly property list<real> clockCurve: [0.65, 0, 0.35, 1, 1, 1]
    property real clockProgress: 0
    property real desktopFade: 0
    property bool unlocking: false
    property bool checkingPassword: false
    property bool batteryPinned: false
    property bool winHeld: false
    readonly property var battery: UPower.displayDevice
    readonly property string batteryStats: battery && battery.isPresent
        ? (battery.state === UPowerDeviceState.Charging ? "[+] " : "") + Math.round(battery.percentage * 100) + "%"
        : "Battery unavailable"
    property bool capsLockOn: false
    readonly property bool animateClock: userSettings.desktop.clock.enabled
    readonly property var mediaPlayers: Mpris.players
    readonly property var currentMedia: mediaPlayers.values.find(player =>
        player.isPlaying && player.trackTitle.length > 0)
        ?? null
    signal clearFields()
    settings.watchFiles: false
    Component.onCompleted: prepareTransition.start()
    Theme { id: theme }
    readonly property UserConfig.Settings userSettings: UserConfig.Settings {}
    PamContext {
        id: auth
        config: "login"
        onCompleted: result => {
            root.checkingPassword = false
            root.clearFields()
            if (result === PamResult.Success) {
                root.unlocking = true
                lock.locked = false
                returnClock.start()
            } else {
                root.status = result === PamResult.Error ? "PAM errored" : "Credential denied"
            }
        }
    }
    Timer {
        interval: 350
        repeat: true
        triggeredOnStart: true
        running: lock.secure && !root.unlocking
        onTriggered: keyboardState.running = true
    }

    Process {
        id: keyboardState
        command: ["hyprctl", "-j", "devices"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const keyboards = JSON.parse(text).keyboards
                    root.capsLockOn = keyboards.some(keyboard => keyboard.capsLock === true)
                } catch (error) {
                    root.capsLockOn = false
                }
            }
        }
    }

    Timer {
        id: prepareTransition
        interval: 100
        onTriggered: centerClock.start()
    }

    SequentialAnimation {
        id: centerClock

        NumberAnimation {
            target: root
            property: "desktopFade"
            to: 1
            duration: 200
        }

        NumberAnimation {
            target: root
            property: "clockProgress"
            from: 0
            to: 1
            duration: 300
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.clockCurve
        }

        onFinished: lock.locked = true
    }

    SequentialAnimation {
        id: returnClock

        NumberAnimation {
            target: root
            property: "clockProgress"
            from: 1
            to: 0
            duration: 300
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.clockCurve
        }

        NumberAnimation {
            target: root
            property: "desktopFade"
            to: 0
            duration: 200
        }

        onFinished: Qt.quit()
    }

    component LockWallpaper: Rectangle {
        color: theme.background
        Image {
            anchors.fill: parent
            source: "file://" + root.userSettings.wallpaperPath
            fillMode: Image.PreserveAspectCrop
        }
        Rectangle {
            anchors.fill: parent
            color: "#60000000"
        }
    }

    component MovingClock: DesktopClock {
        showTimeZones: root.userSettings.desktop.clock.showTimeZones
        expandOnHover: false
        lockProgress: root.animateClock ? root.clockProgress : 1
        x: 20 + ((parent.width - width) / 2 - 20) * lockProgress
        y: 20 + ((parent.height - height) / 2 - 20) * lockProgress
    }

    Variants {
        model: Quickshell.screens
        DesktopLayerWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            mask: Region {}
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "lock-transition"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            // Blend the complete frame. Both clocks occupy the same pixels
            // throughout each fade, and only the opaque overlay animates position.
            Item {
                anchors.fill: parent
                layer.enabled: true
                opacity: root.desktopFade
                LockWallpaper { anchors.fill: parent }
                MovingClock { visible: root.animateClock }
            }
        }
    }

    WlSessionLock {
        id: lock
        onSecureStateChanged: {
            if (secure) {
                auth.start()
            }
        }
        WlSessionLockSurface {
            color: theme.background
            LockWallpaper { anchors.fill: parent }
            MovingClock {
                id: lockClock
                Window.onActiveChanged: if (!Window.active) root.winHeld = false
                alternateSubtext: root.winHeld !== root.batteryPinned ? root.batteryStats : ""
                subtextInteractive: true
                onSubtextTapped: root.batteryPinned = !root.batteryPinned
            }

            Text {
                anchors.bottom: lockClock.top
                anchors.bottomMargin: 4
                anchors.horizontalCenter: lockClock.horizontalCenter
                opacity: unlockControls.opacity * passwordPill.opacity
                text: "Locked"
                color: theme.text
                font.family: theme.sansFont
                font.pixelSize: 18
            }

            Row {
                id: mediaLine
                anchors.top: lockClock.bottom
                anchors.topMargin: 6
                anchors.horizontalCenter: lockClock.horizontalCenter
                spacing: 6
                opacity: lock.secure && !root.unlocking && root.currentMedia !== null ? 1 : 0
                Behavior on opacity {
                    NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
                }

                Image {
                    id: playIcon
                    width: 14
                    height: width
                    anchors.verticalCenter: trackLabel.verticalCenter
                    source: {
                        const svg = playIconFile.text()
                        if (!svg) return ""
                        const tinted = svg.replace(/\sfill="#[0-9a-f]+"/gi, "")
                            .replace("<svg ", '<svg fill="' + theme.mutedText + '" ')
                        return "data:image/svg+xml," + encodeURIComponent(tinted)
                    }
                    FileView {
                        id: playIconFile
                        path: "/usr/share/icons/Adwaita/symbolic/actions/media-playback-start-symbolic.svg"
                    }
                }

                Text {
                    id: trackLabel
                    width: Math.min(implicitWidth, Math.max(0, mediaLine.parent.width - 48 - playIcon.width - mediaLine.spacing))
                    text: root.currentMedia
                        ? [root.currentMedia.trackTitle, root.currentMedia.trackArtist].filter(Boolean).join(" · ")
                        : ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: theme.mutedText
                    font.family: theme.sansFont
                    font.pixelSize: 14
                }
            }

            Column {
                id: unlockControls
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Math.max(0, 32 - spacing - capsLockWarning.implicitHeight)
                anchors.horizontalCenter: parent.horizontalCenter
                opacity: Math.max(0, (root.clockProgress - 0.6) / 0.4)
                spacing: 8

                property bool waitingForPrompt: false

                function handleWin(event, pressed) {
                    if (event.key !== Qt.Key_Meta && event.key !== Qt.Key_Super_L && event.key !== Qt.Key_Super_R) return
                    if (!event.isAutoRepeat) root.winHeld = pressed
                    event.accepted = true
                }
                Keys.onPressed: event => handleWin(event, true)
                Keys.onReleased: event => handleWin(event, false)

                Keys.onEscapePressed: {
                    if (root.checkingPassword) return
                    root.clearFields()
                    root.status = ""
                    field.forceActiveFocus()
                }

                function submit() {
                    if (!lock.secure || root.unlocking || root.checkingPassword || field.text.length === 0) return
                    root.status = ""
                    root.checkingPassword = true
                    if (auth.responseRequired) {
                        auth.respond(field.text)
                    } else {
                        waitingForPrompt = true
                        if (!auth.active && !auth.start()) {
                            waitingForPrompt = false
                            root.checkingPassword = false
                            root.status = "PAM errored"
                        }
                    }
                }

                Connections {
                    target: auth
                    function onPamMessage() {
                        if (!unlockControls.waitingForPrompt || !auth.responseRequired) return
                        unlockControls.waitingForPrompt = false
                        auth.respond(field.text)
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.status
                    visible: text.length > 0
                    color: theme.text
                    font.family: theme.sansFont
                }

                Rectangle {
                    id: passwordPill
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: passwordRow.implicitWidth + 8
                    height: 40
                    radius: height / 2
                    color: theme.background
                    border.color: theme.accent
                    // Keep the field focused so the first keystroke goes into it.
                    opacity: field.displayText.length > 0 || root.checkingPassword || root.status.length > 0 ? 1 : 0
                    Behavior on opacity {
                        NumberAnimation { duration: 180; easing.type: Easing.InOutQuad }
                    }

                    Row {
                        id: passwordRow
                        anchors.centerIn: parent
                        spacing: 8

                        TextField {
                            id: field
                            width: Math.min(280, Math.max(80, unlockControls.parent.width - submitButton.width - 48))
                            height: passwordPill.height
                            leftPadding: 12
                            rightPadding: 12
                            focus: true
                            enabled: !root.unlocking
                            readOnly: root.checkingPassword
                            font.family: theme.sansFont
                            placeholderText: auth.responseRequired ? auth.message : "Password"
                            echoMode: auth.responseVisible ? TextInput.Normal : TextInput.Password
                            color: theme.text
                            placeholderTextColor: theme.mutedFill
                            background: Item {}
                            onAccepted: unlockControls.submit()
                            Connections {
                                target: root
                                function onClearFields() {
                                    unlockControls.waitingForPrompt = false
                                    field.clear()
                                }
                            }
                        }

                        Button {
                            id: submitButton
                            width: height
                            height: field.height - 8
                            anchors.verticalCenter: field.verticalCenter
                            text: "Unlock"
                            enabled: field.displayText.length > 0 && lock.secure && !root.unlocking
                                && !root.checkingPassword
                            hoverEnabled: true
                            Accessible.name: text
                            FileView {
                                id: unlockIcon
                                path: "/usr/share/icons/Adwaita/symbolic/status/changes-allow-symbolic.svg"
                            }
                            contentItem: Item {
                                Image {
                                    anchors.centerIn: parent
                                    width: field.font.pixelSize
                                    height: width
                                    source: {
                                        const svg = unlockIcon.text()
                                        if (!svg) return ""
                                        const tint = submitButton.enabled ? theme.background : theme.mutedText
                                        const tinted = svg.replace(/\sfill="#[0-9a-f]+"/gi, "").replace("<svg ", '<svg fill="' + tint + '" ')
                                        return "data:image/svg+xml," + encodeURIComponent(tinted)
                                    }
                                }
                            }
                            background: Rectangle {
                                radius: height / 2
                                color: !submitButton.enabled ? theme.track
                                    : submitButton.down ? Qt.darker(theme.accent, 1.15)
                                    : submitButton.hovered ? Qt.lighter(theme.accent, 1.08)
                                    : theme.accent
                                border.width: submitButton.activeFocus ? 2 : 0
                                border.color: theme.text
                            }
                            onClicked: {
                                field.forceActiveFocus()
                                unlockControls.submit()
                            }
                        }
                    }
                }

                Text {
                    id: capsLockWarning
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Caps Lock is on"
                    opacity: passwordPill.opacity * capsLockOpacity
                    property real capsLockOpacity: root.capsLockOn ? 1 : 0
                    Behavior on capsLockOpacity {
                        NumberAnimation { duration: 180; easing.type: Easing.InOutQuad }
                    }
                    color: theme.accent
                    font.family: theme.sansFont
                }

            }
        }
    }
}
