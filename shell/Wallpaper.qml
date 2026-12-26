import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.night
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "my-dune-wallpaper"

    ShaderEffect {
        id: dunes
        anchors.fill: parent
        property real time: 0
        property real aspect: width / Math.max(height, 1)
        fragmentShader: "dunes.frag.qsb"
        // Slow sand looks the same at 30 fps as at 144. On battery it stands still and costs nothing.
        Timer {
            interval: 33; repeat: true
            running: Theme.animate
            onTriggered: dunes.time = (dunes.time + 0.033) % 3600
        }
    }
}
