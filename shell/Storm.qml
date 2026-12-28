import QtQuick

// A sandstorm over its parent. blow() starts it; clear when it is over, and always on battery.
ShaderEffect {
    id: root
    property int duration: 900
    property int curve: Easing.Linear
    property real blown: 1
    property real night: Theme.nightness
    property real aspect: width / Math.max(height, 1)
    function blow() { if (Theme.animate) pass.restart(); }
    anchors.fill: parent
    visible: blown < 1
    fragmentShader: "storm.frag.qsb"
    NumberAnimation { id: pass; target: root; property: "blown"; from: 0; to: 1; duration: root.duration; easing.type: root.curve }
}
