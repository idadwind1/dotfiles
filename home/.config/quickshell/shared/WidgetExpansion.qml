import ".." as Config
import QtQuick

Behavior {
    readonly property Config.Settings settings: Config.Settings {}
    enabled: settings.expansionDuration > 0
    NumberAnimation {
        duration: settings.expansionDuration
        easing.type: Easing.OutCubic
    }
}
