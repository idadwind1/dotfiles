import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: notification
    required property var player
    signal requested(bool manual)
    signal cleared()

    property bool initialized: false
    property string lastTrack: ""
    readonly property string trackKey: player && player.trackTitle
        ? JSON.stringify([player.dbusName, player.metadata["mpris:trackid"] ?? "",
            player.trackTitle, player.trackArtist, player.trackAlbum]) : ""

    function reveal(manualRequest = false) {
        if (player) requested(manualRequest);
    }

    IpcHandler {
        target: "songPopup"
        function preview(): void { notification.reveal(true); }
        function next(): void {
            if (notification.player?.canGoNext) notification.player.next();
        }
        function previous(): void {
            if (notification.player?.canGoPrevious) notification.player.previous();
        }
        function togglePlaying(): void {
            if (notification.player?.canTogglePlaying) notification.player.togglePlaying();
        }
    }

    // Let players publish their initial metadata without a startup notification.
    Timer {
        interval: 1500
        running: true
        onTriggered: {
            notification.lastTrack = notification.trackKey;
            notification.initialized = true;
        }
    }

    onTrackKeyChanged: {
        if (initialized) settle.restart();
    }
    Timer {
        id: settle
        interval: 250
        onTriggered: {
            const changed = notification.trackKey !== notification.lastTrack;
            notification.lastTrack = notification.trackKey;
            if (!notification.trackKey) {
                notification.cleared();
            } else if (changed) {
                notification.reveal();
            }
        }
    }

}
