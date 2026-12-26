import QtQuick

// The pain box: keys heat it, a wrong password brings the needle, the right one opens it.
Item {
    id: root
    function beat() {
        cool.stop();
        warm.to = Math.min(1, box.heat + 0.22);
        warm.restart();
    }
    function fail() { needle.restart(); }
    function leave() { cool.stop(); warm.to = 1; warm.restart(); opening.start(); }

    ShaderEffect {
        id: box
        anchors.fill: parent
        property real night: Theme.nightness
        property real aspect: width / Math.max(height, 1)
        property real time: 0
        property real heat: 0
        property real needle: 0
        property real opening: 0
        fragmentShader: "box.frag.qsb"

        // A cold box does not move, so it costs nothing.
        FrameAnimation {
            running: Theme.animate && box.heat > 0
            onTriggered: box.time = (box.time + frameTime) % 3600
        }
        NumberAnimation { id: warm; target: box; property: "heat"; duration: 120; onFinished: if (!opening.running) cool.start() }
        NumberAnimation { id: cool; target: box; property: "heat"; to: 0; duration: 5000; easing.type: Easing.InOutQuad }
        SequentialAnimation {
            id: needle
            NumberAnimation { target: box; property: "needle"; to: 1; duration: 140; easing.type: Easing.OutExpo }
            PauseAnimation { duration: 900 }
            NumberAnimation { target: box; property: "needle"; to: 0; duration: 500; easing.type: Easing.InQuad }
        }
        NumberAnimation { id: opening; target: box; property: "opening"; to: 1; duration: 680 }
    }
}
