pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

// The one player that the bar shows and the media keys control.
Singleton {
    id: root
    // What plays now, else what played last, so that a second press resumes what the first one paused.
    readonly property var playing: Mpris.players.values.find(p => p.isPlaying) ?? null
    property var played: null
    onPlayingChanged: if (playing) played = playing
    readonly property var player: playing ?? (Mpris.players.values.includes(played) ? played : Mpris.players.values.find(p => p.trackTitle)) ?? null

    function toggle() { if (player?.canTogglePlaying) player.togglePlaying(); }

    IpcHandler {
        target: "media"
        function toggle(): void { root.toggle(); }
        function next(): void { if (root.player?.canGoNext) root.player.next(); }
        function previous(): void { if (root.player?.canGoPrevious) root.player.previous(); }
    }
}
