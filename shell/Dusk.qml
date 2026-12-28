import QtQuick
import Quickshell
import Quickshell.Wayland

// A sandstorm crosses the screen when day turns to night or night to day. Never over a full-screen window, and clicks go through.
PanelWindow {
    id: root
    required property var modelData
    screen: modelData
    visible: storm.blown < 1
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "my-dune-dusk"

    Connections {
        target: Theme
        function onIsNightChanged() { if (Theme.animate) { storm.blow(); gather.restart(); } }
    }
    // The colours change behind it, so it thickens first and only then blows off.
    Storm { id: storm; duration: 5000; curve: Easing.InCubic }
    // Not from 0: niri hardly draws a surface that starts out transparent.
    NumberAnimation { id: gather; target: storm; property: "opacity"; from: 0.05; to: 1; duration: 1300; easing.type: Easing.InOutQuad }
}
