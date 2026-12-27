import QtQuick
import Quickshell
import Quickshell.Wayland

// On battery with 20% or less the edges of the screen dry out. Clicks go through it.
Scope {
    id: root
    readonly property bool low: Theme.lowWater
    readonly property bool dire: low && Theme.water <= 0.1
    onLowChanged: if (low && !dire) warn("Find water")
    onDireChanged: if (dire) warn("The last drops")
    function warn(title) { Study.show("Stillsuit", title, `${Math.round(Theme.water * 100)}% battery left. Plug in the charger.`, 15000); }

    Variants {
        model: root.low ? Quickshell.screens : []
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusiveZone: 0 // below the bar, which has to stay readable
            color: "transparent"
            mask: Region {}
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "my-dune-thirst"
            ShaderEffect {
                anchors.fill: parent
                property real aspect: width / Math.max(height, 1)
                property real dry: Math.max(0.2, 1 - Theme.water * 5)
                fragmentShader: "dry.frag.qsb"
            }
        }
    }
}
