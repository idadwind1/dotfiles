import ".." as UserConfig
import QtQuick

QtObject {
    readonly property UserConfig.Settings settings: UserConfig.Settings {}
    property string theme: settings.theme.flavor
    property string monoFont: settings.theme.monoFont
    property string sansFont: settings.theme.sansFont

    readonly property var palettes: ({
        latte: {
            accent: "#ea76cb", background: "#eff1f5", text: "#4c4f69",
            track: "#bcc0cc", mutedFill: "#6c6f85", mutedText: "#8c8fa1"
        },
        frappe: {
            accent: "#f4b8e4", background: "#303446", text: "#c6d0f5",
            track: "#51576d", mutedFill: "#a5adce", mutedText: "#838ba7"
        },
        macchiato: {
            accent: "#f5bde6", background: "#24273a", text: "#cad3f5",
            track: "#494d64", mutedFill: "#a5adcb", mutedText: "#8087a2"
        },
        mocha: {
            accent: "#f5c2e7", background: "#1e1e2e", text: "#cdd6f4",
            track: "#45475a", mutedFill: "#a6adc8", mutedText: "#7f849c"
        }
    })

    readonly property var palette: palettes[theme] ?? palettes.frappe
    readonly property color accent: palette.accent
    readonly property color background: palette.background
    readonly property color text: palette.text
    readonly property color track: palette.track
    readonly property color mutedFill: palette.mutedFill
    readonly property color mutedText: palette.mutedText
}
