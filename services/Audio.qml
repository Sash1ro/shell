pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    property PwNode sink: Pipewire.defaultAudioSink //Output
    property PwNode source: Pipewire.defaultAudioSource //Input
    property bool ready: sink?.ready ?? false
    property real volume: sink?.audio?.volume ?? 0

    readonly property list<var> appOutputs: Pipewire?.nodes?.values.filter(n => n.isStream && n.isSink && n.audio) ?? null
    readonly property list<var> appInputs: Pipewire?.nodes?.values.filter(n => n.isStream && !n.isSink && n.audio) ?? null
    readonly property list<var> inputs: Pipewire?.nodes?.values.filter(n => !n.isStream && !n.isSink && n.audio) ?? null
    readonly property list<var> outputs: Pipewire?.nodes?.values.filter(n => !n.isStream && n.isSink && n.audio) ?? null

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    function init() {
        Logger.info("Services", "Audio initialized");
    }

    function resolveTarget(target = null): PwNode {
        if (target !== null)
            return target;
        else
            return sink;
    }

    function getVolumeIcon(target = null): string {
        let sink = resolveTarget(target);
        if (!sink || sink.audio?.muted || !root.ready)
            return "no_sound";
        if (sink?.audio?.volume <= 0.02)
            return "volume_mute";
        if (sink?.audio?.volume < 0.5)
            return "volume_down";
        return "volume_up";
    }

    function getMicIcon(): string {
        if (!source || source.audio?.muted || !root.ready || source.audio?.volume <= 0.02)
            return "mic_off";
        return "mic";
    }

    function setDefaultSink(node): void {
        Pipewire.preferredDefaultAudioSink = node;
    }

    function setDefaultSource(node): void {
        Pipewire.preferredDefaultAudioSource = node;
    }

    function toggleMute(target = null): void {
        let sink = resolveTarget(target);
        sink.audio.muted = !sink.audio.muted;
    }

    function toggleMicMute(): void {
        source.audio.muted = !source.audio.muted;
    }

    function volumeUp() {
        const currentVolume = root.volume;
        const step = currentVolume < 0.1 ? 0.01 : 0.02 || 0.2;
        root.sink.audio.volume = Math.min(1, root.sink.audio.volume + step);
    }

    function volumeDown() {
        const currentVolume = root.volume;
        const step = currentVolume < 0.1 ? 0.01 : 0.02 || 0.2;
        root.sink.audio.volume -= step;
    }

    Connections {
        target: root.sink?.audio ?? null
        function onVolumeChanged() {
            root.volume = root.sink?.audio.volume;
        }
    }
}
