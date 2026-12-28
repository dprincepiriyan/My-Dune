import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland

// Volume and brightness popup.
PanelWindow {
    id: root
    property string label: ""
    property int percent: 0
    property bool muted: false
    property string message: ""
    readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null

    visible: false
    anchors.bottom: true
    margins.bottom: 70
    implicitWidth: 300
    implicitHeight: 58
    exclusionMode: ExclusionMode.Ignore
    color: Qt.alpha(Theme.ground, 0.90)
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "my-dune-osd"

    function show(name, value, off) {
        message = "";
        label = name;
        percent = value;
        muted = off;
        visible = true;
        hide.restart();
    }
    function showVolume() {
        // Values also arrive when the sink first appears or changes; those are not key presses.
        if (settle.running || !audio) return;
        show("Volume", Math.round(audio.volume * 100), audio.muted);
        Sounds.play("tick");
    }

    onAudioChanged: settle.restart()
    Timer { id: settle; interval: 1000; running: true }
    Timer { id: hide; interval: 1400; onTriggered: root.visible = false }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    Connections {
        target: root.audio
        function onVolumeChanged() { root.showVolume(); }
        function onMutedChanged() { root.showVolume(); }
    }
    IpcHandler {
        target: "osd"
        function brightness(percent: int): void { root.show("Brightness", percent, false); }
        function message(name: string, text: string): void { root.show(name, 100, false); root.message = text; }
    }

    Text {
        anchors { left: parent.left; top: parent.top; leftMargin: 20; topMargin: 14 }
        text: root.label.toUpperCase()
        color: Theme.dust
        font { family: Theme.font; pixelSize: 10; letterSpacing: 3; weight: Font.Medium }
    }
    Text {
        anchors { right: parent.right; top: parent.top; rightMargin: 20; topMargin: 13 }
        text: root.message ? root.message.toUpperCase() : root.muted ? "MUTED" : root.percent + "%"
        color: root.muted ? Theme.danger : Theme.sand
        font { family: Theme.font; pixelSize: 11; letterSpacing: 2; weight: Font.Medium }
    }
    Rectangle {
        id: track
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 20; bottomMargin: 16 }
        height: 3
        color: Theme.dusk
        Rectangle {
            height: parent.height
            width: track.width * Math.min(root.percent, 100) / 100
            color: root.muted ? Theme.dust : root.label === "Volume" ? Theme.ibad : Theme.spice
            Behavior on width { enabled: Theme.animate; NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
        }
    }
}
