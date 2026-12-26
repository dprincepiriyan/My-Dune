import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.night
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "my-dune-wallpaper"

    // Night falls at 18:00 and lifts at 06:00.
    SystemClock { id: clock; precision: SystemClock.Minutes }
    property real night: clock.hours >= 18 || clock.hours < 6 ? 1 : 0
    Behavior on night { enabled: Theme.animate; NumberAnimation { duration: 4000; easing.type: Easing.InOutQuad } }

    ShaderEffect {
        id: dunes
        property real night: root.night
        anchors.fill: parent
        visible: false
        layer.enabled: true
        property real aspect: width / Math.max(height, 1)
        fragmentShader: "dunes.frag.qsb"
    }

    ShaderEffect {
        id: sand
        property real night: root.night
        anchors.fill: parent
        property var land: dunes
        property real time: 0
        property real aspect: dunes.aspect
        fragmentShader: "sand.frag.qsb"
        // On battery the sand stands still and costs nothing.
        FrameAnimation {
            running: Theme.animate
            onTriggered: sand.time = (sand.time + frameTime) % 3600
        }
    }
}
