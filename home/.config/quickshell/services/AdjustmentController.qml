import ".." as Config
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Scope {
    id: popup
    readonly property Config.Settings settings: Config.Settings {}
    required property bool dnd
    signal requested()

    readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
    readonly property var microphone: Pipewire.defaultAudioSource?.audio ?? null
    property bool lidClosed: false
    property bool ready: false
    readonly property bool showAudioPopups: ready && !lidClosed && !lidWakeGuard.running
    property string mode: "volume"
    readonly property bool displayingBrightness: mode === "brightness"
    readonly property bool displayingMicrophone: mode === "microphone"
    readonly property bool displayingRadios: mode === "radios"
    property bool radiosBlocked: false
    readonly property bool displayingDnd: mode === "dnd"
    readonly property bool displayingClock: mode === "clock"
    readonly property bool displayingRecording: mode === "recording"
    readonly property var recordingMessages: ({
        started: "Recording started",
        saved: "Saved: {filename}",
        unavailable: "Screen recorder unavailable",
        failed: "Recording could not be saved"
    })

    property string recordingStatus: ""
    property string recordingFilename: ""
    property string clockLabel: ""
    readonly property bool displayingBattery: mode === "battery"
    property string batteryLabel: ""
    property string batteryIcon: "battery-missing-symbolic"

    function batteryIconName(percent, state) {
        const level = Math.max(0, Math.min(100, parseFloat(percent)));
        if (!Number.isFinite(level)) return "battery-missing-symbolic";
        const charging = state === "charging";
        if (state === "fully-charged" || (charging && level === 100))
            return "battery-level-100-charged-symbolic";
        if (state === "discharging" && level > 0 && level <= 10)
            return level <= 5 ? "battery-caution-symbolic" : "battery-low-symbolic";

        const step = level === 100 ? 100 : Math.min(90, Math.round(level / 10) * 10);
        const suffix = charging ? "-charging" : state === "pending-charge" ? "-plugged-in" : "";
        return "battery-level-" + step + suffix + "-symbolic";
    }
    property int brightnessPercentage: 0
    readonly property int percentage: displayingBrightness
        ? brightnessPercentage : Math.round((audio?.volume ?? 0) * 100)

    function reveal(nextMode: string) {
        mode = nextMode;
        popup.requested();
    }

    function setLevel(percent: int) {
        popup.requested();
        if (displayingBrightness) {
            Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/tools/adjust-brightness",
                "set", String(percent)]);
        } else if (audio) {
            audio.volume = percent / 100;
        }
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource].filter(node => node != null)
    }

    IpcHandler {
        target: "adjustment"
        function clock(): void {
            const now = new Date();
            popup.clockLabel = popup.settings.displayDigits(Qt.formatTime(now, "HH:mm") + " " + Qt.formatDate(now, "ddd, MMM d, yyyy"));
            popup.reveal("clock");
        }
        function recording(status: string, filename: string): void {
            if (!Object.prototype.hasOwnProperty.call(popup.recordingMessages, status)) return;
            popup.recordingStatus = status;
            popup.recordingFilename = filename;
            popup.reveal("recording");
        }
        function battery(): void {
            lidBattery.report();
        }
        function brightness(percentage: int): void {
            popup.brightnessPercentage = percentage;
            popup.reveal("brightness");
        }
    }

    Connections {
        target: popup.audio
        function onVolumesChanged() { if (popup.showAudioPopups) popup.reveal("volume"); }
        function onMutedChanged() { if (popup.showAudioPopups) popup.reveal("volume"); }
    }

    Connections {
        target: popup.microphone
        function onMutedChanged() {
            if (popup.showAudioPopups)
                popup.reveal("microphone");
        }
    }

    Timer {
        id: lidWakeGuard
        interval: 2000
    }

    RadioMonitor {
        onReported: blocked => {
            popup.radiosBlocked = blocked;
            popup.reveal("radios");
        }
    }

    Timer {
        interval: 500
        running: true
        onTriggered: popup.ready = true
    }

    LidBatteryMonitor {
        id: lidBattery
        onLidChanged: closed => {
            popup.lidClosed = closed;
            if (!closed)
                lidWakeGuard.restart();
        }
        onLowBattery: percentage => {
            popup.batteryIcon = popup.batteryIconName(percentage, "discharging");
            popup.batteryLabel = popup.settings.batteryWarnings[lidBattery.lastWarning].replaceAll("{percent}", percentage);
            popup.reveal("battery");
        }
        onReported: (percentage, state) => {
            popup.batteryIcon = popup.batteryIconName(percentage, state);
            const status = state === "charging" ? ", Charging"
                : state === "fully-charged" ? ", Full" : "";
            popup.batteryLabel = "Battery " + percentage + status;
            popup.reveal("battery");
        }
    }

    readonly property bool showProgress: mode === "volume" || displayingBrightness
    readonly property bool dimProgress: !popup.displayingBrightness && !!popup.audio?.muted
    readonly property string label: popup.displayingClock ? popup.clockLabel
        : popup.displayingRecording ? popup.recordingMessages[recordingStatus].replace("{filename}", () => recordingFilename)
        : popup.displayingBattery ? popup.batteryLabel
        : popup.displayingDnd ? (dnd ? "Do Not Disturb on" : "Do Not Disturb off")
        : popup.displayingRadios ? (popup.radiosBlocked ? "rfkill all blocked" : "rfkill all unblocked")
        : popup.displayingMicrophone ? (popup.microphone?.muted ? "Microphone muted" : "Microphone on")
        : percentage + "%"
    readonly property string iconPath: {
        if (displayingRecording) return "actions/media-record-symbolic";
        if (displayingClock) return "legacy/preferences-system-time-symbolic";
        if (displayingBattery) return "status/" + batteryIcon;
        if (displayingDnd)
            return dnd ? "status/notifications-disabled-symbolic" : "legacy/preferences-system-notifications-symbolic";
        if (displayingRadios)
            return radiosBlocked ? "status/airplane-mode-symbolic" : "status/airplane-mode-disabled-symbolic";
        if (displayingMicrophone)
            return microphone?.muted ? "status/microphone-sensitivity-muted-symbolic" : "devices/audio-input-microphone-symbolic";
        if (displayingBrightness) return "status/display-brightness-symbolic";
        return audio?.muted || percentage === 0 ? "status/audio-volume-muted-symbolic" : "status/audio-volume-high-symbolic";
    }
    readonly property url iconSource: "file:///usr/share/icons/Adwaita/symbolic/" + iconPath + ".svg"
}
