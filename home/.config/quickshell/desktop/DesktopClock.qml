import ".." as Config
import "../shared"
import QtQuick
import Quickshell

Rectangle {
    id: clockPanel
    readonly property Config.Settings settings: Config.Settings {}
    required property bool showTimeZones
    property bool expandOnHover: true
    property string alternateSubtext: ""
    property bool subtextInteractive: false
    signal subtextTapped()
    property real lockProgress: 0

    readonly property real textWidth: Math.max(clockTime.implicitWidth, clockDate.implicitWidth)
    readonly property real timezoneExtraWidth: showTimeZones ? Math.max(0, worldClocks.naturalWidth - textWidth) : 0
    Theme { id: theme }

    SystemClock {
        id: clock
        precision: clockHover.hovered ? SystemClock.Seconds : SystemClock.Minutes
    }
    HoverHandler { id: clockHover; enabled: clockPanel.expandOnHover }
    width: textWidth + timezoneExtraWidth * (1 - lockProgress) + 28
    clip: true
    WidgetExpansion on width { enabled: clockPanel.expandOnHover && settings.expansionDuration > 0 }
    height: timeBlock.implicitHeight + 20
    radius: 14
    color: Qt.alpha(theme.background, 0.78 * (1 - lockProgress))

    Column {
        id: timeBlock
        anchors.centerIn: parent
        width: clockPanel.width - 28
        spacing: 1

        Text {
            id: clockTime
            x: (timeBlock.width - width) / 2 * clockPanel.lockProgress
            text: clockPanel.settings.displayDigits(Qt.formatTime(clock.date, clockHover.hovered ? "HH:mm:ss" : "HH:mm"))
            color: theme.accent
            font.family: theme.sansFont
            font.pixelSize: 60
            font.weight: Font.DemiBold
        }

        Text {
            id: clockDate
            x: (timeBlock.width - width) / 2 * clockPanel.lockProgress
            text: clockPanel.settings.displayDigits(clockPanel.alternateSubtext || Qt.formatDate(clock.date, clockHover.hovered ? "dddd, MMMM d, yyyy" : "ddd, MMM d"))
            color: theme.text
            font.family: theme.sansFont
            font.pixelSize: 20
            TapHandler {
                enabled: clockPanel.subtextInteractive
                onTapped: clockPanel.subtextTapped()
            }
        }

        Item {
            visible: clockPanel.showTimeZones && clockPanel.lockProgress < 1
            width: timeBlock.width
            height: (worldClocks.implicitHeight + 8) * (1 - clockPanel.lockProgress)
            opacity: 1 - clockPanel.lockProgress
            clip: true

            WorldClocks {
                id: worldClocks
                y: 8
                width: Math.max(parent.width, naturalWidth)
                date: clock.date
                expanded: clockHover.hovered
            }
        }
    }
}
