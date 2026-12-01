pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

QtObject {
    id: root

    readonly property var players: Mpris.players

    readonly property MprisPlayer activePlayer: {
        const list = Mpris.players.values;
        for (let i = 0; i < list.length; i++) {
            if (list[i].playbackState === MprisPlaybackState.Playing) return list[i];
        }
        return list.length > 0 ? list[0] : null;
    }

    readonly property bool hasPlayer: root.activePlayer !== null
    readonly property bool isPlaying: root.activePlayer?.playbackState === MprisPlaybackState.Playing
    readonly property string trackTitle: root.activePlayer?.trackTitle || "No Title"
    readonly property string trackArtist: root.activePlayer?.trackArtist || ""
    readonly property string trackAlbum: root.activePlayer?.trackAlbum || ""
    readonly property string trackArtUrl: root.activePlayer?.trackArtUrl ?? ""

    readonly property bool canTogglePlaying: root.activePlayer?.canTogglePlaying ?? false
    readonly property bool canGoNext: root.activePlayer?.canGoNext ?? false
    readonly property bool canGoPrevious: root.activePlayer?.canGoPrevious ?? false
    readonly property real position: root.activePlayer?.position ?? 0
    readonly property real length: root.activePlayer?.length ?? 0

    function togglePlaying() {
        if (root.activePlayer) root.activePlayer.togglePlaying();
    }

    function play() {
        if (root.activePlayer) root.activePlayer.play();
    }

    function pause() {
        if (root.activePlayer) root.activePlayer.pause();
    }

    function next() {
        if (root.activePlayer) root.activePlayer.next();
    }

    function previous() {
        if (root.activePlayer) root.activePlayer.previous();
    }
}
