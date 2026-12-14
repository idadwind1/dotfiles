import QtQuick
import Quickshell

QtObject {
    // Use Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) for clocks and workspace labels.
    readonly property bool arabicIndicDigits: false

    function displayDigits(value: var): string {
        const text = String(value);
        return arabicIndicDigits ? text.replace(/[0-9]/g, digit => "٠١٢٣٤٥٦٧٨٩"[Number(digit)]) : text;
    }

    // Wallpaper used by the lock screen and its transition.
    readonly property string wallpaperPath: Quickshell.env("HOME") + "/sea.png"

    readonly property var theme: ({
        flavor: "frappe", // latte, frappe, macchiato, mocha
        sansFont: "Jua",
        monoFont: "Maple Mono NF"
    })

    // Set to 0 for instant widget and popup resizing.
    readonly property int expansionDuration: 200

    // {percent} includes the percent sign and uses the actual battery reading.
    readonly property var batteryWarnings: ({
        10: "Low battery. {percent} remaining",
        5: "Low battery!! only {percent}",
        2: "LOW BATTERY!!! PLUG ME IN!!"
    })

    // Each command is an executable followed by its arguments.
    readonly property var powerActions: [
        { label: "Shutdown", icon: "system-shutdown-symbolic", command: ["systemctl", "poweroff"] },
        { label: "Reboot", icon: "system-reboot-symbolic", command: ["systemctl", "reboot"] },
        { label: "Suspend", icon: "weather-clear-night-symbolic", command: ["systemctl", "suspend"] },
        { label: "Hibernate", icon: "document-save-symbolic", command: ["systemctl", "hibernate"] },
        { label: "Quit Hyprland", icon: "system-log-out-symbolic", command: ["hyprctl", "dispatch", "hl.dsp.exit()"] }
    ]

    readonly property var desktop: ({
        clock: { enabled: true, showTimeZones: true },
        tray: { enabled: true },
        todo: { enabled: true },
        systemStatus: { enabled: true },
        nowPlaying: { enabled: true },
        performance: { enabled: true },
        log: { enabled: true },
        visualizer: { enabled: true }
    })
}
