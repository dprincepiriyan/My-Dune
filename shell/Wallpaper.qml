import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.ground
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "my-dune-wallpaper"

    ShaderEffect {
        id: dunes
        property real night: Theme.nightness
        anchors.fill: parent
        visible: false
        layer.enabled: true
        property real aspect: width / Math.max(height, 1)
        fragmentShader: "dunes.frag.qsb"
    }

    ShaderEffect {
        id: sand
        property real night: Theme.nightness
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
