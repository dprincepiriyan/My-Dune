pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Wayland

// Sound, brightness and power mode.
Flyout {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var outputs: root.visible ? Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio) : []
    property real light: -1 // unknown until brightnessctl answers
    WlrLayershell.namespace: "my-dune-controls"
    title: "Stillsuit"
    onOpened: { read.running = true; volume.forceActiveFocus(); }

    IpcHandler {
        target: "controls"
        function toggle(): void { root.open = !root.open; }
    }
    PwObjectTracker { objects: root.visible ? [root.sink, root.source, ...root.outputs] : [] }
    Process {
        id: read
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector { onStreamFinished: { const p = parseInt(text.split(",")[3]); if (!isNaN(p)) root.light = p / 100; } }
    }
    // One at a time; the newest value waits for its turn.
    Process {
        id: write
        property int sent: -1
        function push() {
            const p = Math.round(root.light * 100);
            if (running || p === sent) return;
            sent = p;
            command = ["brightnessctl", "-q", "-c", "backlight", "set", p + "%"];
            running = true;
        }
        onExited: push()
    }

    Slide {
        id: volume
        width: root.innerWidth
        label: "Volume"
        visible: root.sink?.audio != null
        value: root.sink?.audio?.volume ?? 0
        note: root.sink?.audio?.muted ? "Muted" : Math.round(value * 100) + "%"
        tint: root.sink?.audio?.muted ? Theme.edge : Theme.ibad
        onMoved: to => root.sink.audio.volume = to
        onPressedNote: root.sink.audio.muted = !root.sink.audio.muted
    }
    Slide {
        width: root.innerWidth
        label: "Microphone"
        visible: root.source?.audio != null
        value: root.source?.audio?.volume ?? 0
        note: root.source?.audio?.muted ? "Muted" : Math.round(value * 100) + "%"
        tint: root.source?.audio?.muted ? Theme.edge : Theme.ibad
        onMoved: to => root.source.audio.volume = to
        onPressedNote: root.source.audio.muted = !root.source.audio.muted
    }
    Slide {
        width: root.innerWidth
        label: "Brightness"
        visible: root.light >= 0
        value: root.light
        tint: Theme.spice
        // Never quite dark, like the brightness keys.
        onMoved: to => { root.light = Math.max(0.05, to); write.push(); }
    }

    Column {
        width: root.innerWidth
        visible: root.outputs.length > 1
        Repeater {
            model: ScriptModel { values: root.outputs }
            Flyout.Entry {
                id: output
                required property var modelData
                width: parent.width
                height: 34
                text: modelData.description || modelData.name
                lit: modelData === root.sink
                note: lit ? "In use" : ""
                onPicked: Pipewire.preferredDefaultAudioSink = modelData
                picture: Rectangle { width: 8; height: 8; x: 4; y: 3; radius: 4; color: output.lit ? Theme.ibad : "transparent"; border { width: 1; color: output.lit ? Theme.ibad : Theme.dust } }
            }
        }
    }

    Row {
        spacing: 22
        Repeater {
            model: [
                { name: "Save water", profile: PowerProfile.PowerSaver },
                { name: "Balanced", profile: PowerProfile.Balanced },
                { name: "Full power", profile: PowerProfile.Performance }
            ].filter(p => p.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)
            Flyout.Press {
                required property var modelData
                readonly property bool now: PowerProfiles.profile === modelData.profile
                text: modelData.name
                onPressed: PowerProfiles.profile = modelData.profile
                Rectangle { visible: parent.now; anchors { top: parent.bottom; topMargin: 4 } width: parent.width; height: 2; color: Theme.ibad }
            }
        }
    }
    Flyout.Press { text: Sounds.on ? "Desert sounds: on" : "Desert sounds: off"; onPressed: Sounds.toggle() }
    Item { width: 1; height: 1 }
}
