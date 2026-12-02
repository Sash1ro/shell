pragma Singleton
pragma ComponentBehavior: Bound
import Quickshell.Services.Mpris
import QtQuick
import Quickshell

Singleton {
    id: root

    property MprisPlayer currentPlayer: null
    property real currentPlayerPosition: 0
    property var currentPlayerIndex: null
    property string preferredPlayer: ""
    property var bannedPlayers: []
    property bool seeking: false
    property bool isPlaying: currentPlayer !== null

    function resolveTarget(target) : MprisPlayer {
        return target === null ? currentPlayer : target;
    }

    function init(): void {
        updateCurrent();
        Logger.info("Services", "Media initialized");
    }

    function updateCurrent() {
        let newP = getActive();
        if (newP && currentPlayer !== newP) {
            currentPlayer = newP;
        }
    }

    function getPlayers() {
        if (!Mpris.players?.values)
            return null;

        const players = Mpris.players.values.filter(player => {
            if (!player.canControl)
                return false;

            const id = player.identity?.toLowerCase().split(" ")[0] || "";
            const name = player.name?.toLowerCase() || "";

            return !bannedPlayers.includes(id) && !bannedPlayers.includes(name);
        });

        if (players.length === 0)
            return null;

        players.sort((a, b) => {
            const nameA = (a.identity || a.name || "").toLowerCase();
            const nameB = (b.identity || b.name || "").toLowerCase();
            return nameA.localeCompare(nameB);
        });

        return players;
    }

    function getActive() {
        let players = getPlayers();

        if (!players)
            return null;

        for (let i = 0; i < players.length; i++) {
            let player = players[i];
            if (player.playbackState === MprisPlaybackState.Playing) {
                return player;
            }
        }

        if (preferredPlayer !== "") {
            for (let i = 0; i < players.length; i++) {
                let player = players[i];
                let id = player.identity.toLowerCase() || "";
                let pref = preferredPlayer.toLowerCase();
                if (id.includes(pref)) {
                    return player;
                }
            }
        }

        if (currentPlayerIndex < players.length) {
            return players[currentPlayerIndex];
        } else {
            currentPlayerIndex = 0;
            return players[0];
        }
    }

    function play(target = null) {
        target = resolveTarget(target);
        if (target && target.canPlay) {
            target.play();
        }
    }

    function pause(target = null) {
        target = resolveTarget(target);
        if (target && target.canPause) {
            target.pause();
        }
    }

    function focus(target = null) {
        target = resolveTarget(target);
        if (target && target.canRaise) {
            target.raise();
        }
        HyprlandService.focusByStr(target.desktopEntry);
    }

    function playPause(target = null) {
        target = resolveTarget(target);
        if (target && target.canTogglePlaying) {
            target.togglePlaying();
        }
    }

    function toggleShuffle(target = null) {
        target = resolveTarget(target);
        if (target && target.shuffleSupported) {
            target.shuffle = !target.shuffle;
        }
    }

    function offLoop(target = null) {
        target = resolveTarget(target);
        if (target && target.loopSupported) {
            target.loopState = MprisLoopState.None;
        }
    }

    function toggleLoop(target = null): void {
        target = resolveTarget(target);
        if (target && target.loopSupported) {
            switch (target.loopState) {
            case MprisLoopState.None:
                target.loopState = MprisLoopState.Playlist;
                break;
            case MprisLoopState.Track:
                target.loopState = MprisLoopState.None;
                break;
            case MprisLoopState.Playlist:
                target.loopState = MprisLoopState.Track;
                break;
            }
        }
    }

    function getLoopIcon(target = null): string {
        target = resolveTarget(target);
        if (target && target.loopSupported) {
            switch (target.loopState) {
            case MprisLoopState.None:
                return "repeat";
                break;
            case MprisLoopState.Track:
                return "repeat_one";
                break;
            case MprisLoopState.Playlist:
                return "repeat";
                break;
            }
        }
    }

    function getPlayIcon(target = null): string {
        target = resolveTarget(target);
        return target.isPlaying ? "pause" : "play_arrow";
    }

    function next(target = null) {
        target = resolveTarget(target);
        if (target && target.canGoNext) {
            currentPlayerPosition = 0;
            target.next();
        }
    }

    function previous(target = null) {
        target = resolveTarget(target);
        if (target && target.canGoPrevious) {
            currentPlayerPosition = 0;
            target.previous();
        }
    }

    function seek(value, target = null) {
        Media.seeking = false;
        target = resolveTarget(target);
        if (target && target.canSeek) {
            currentPlayerPosition = value;
            target.position = value;
        }
    }

    function raise(target = null) {
        target = resolveTarget(target);
        if (target && target.canRaise) {
            target.raise();
        }
    }

    Timer {
        id: playerStateMonitor
        interval: 2000
        repeat: true
        running: true
        onTriggered: {
            if (!currentPlayer || !currentPlayer.isPlaying || currentPlayer.playbackState !== MprisPlaybackState.Playing) {
                updateCurrent();
            }
        }
    }

    Connections {
        target: Mpris.players
        function onValuesChanged() {
            updateCurrent();
        }
    }
}
