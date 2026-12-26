import QtQuick
import Quickshell

// Dunes with a thumper: keys beat it, a wrong password sinks it, the right one brings the worm.
Item {
    id: root
    function beat() {
        sand.beats = Qt.vector4d(0, sand.beats.x, sand.beats.y, sand.beats.z);
        thump.restart();
    }
    function fail() { sink.restart(); }
    function leave() { rise.start(); }

    SystemClock { id: clock; precision: SystemClock.Minutes }
    ShaderEffect {
        id: dunes
        anchors.fill: parent
        visible: false
        layer.enabled: true
        property real night: Theme.nightness
        property real aspect: width / Math.max(height, 1)
        fragmentShader: "dunes.frag.qsb"
    }
    ShaderEffect {
        id: sand
        anchors.fill: parent
        property var land: dunes
        property real night: Theme.nightness
        property real aspect: dunes.aspect
        property real time: 0
        property vector4d beats: Qt.vector4d(9, 9, 9, 9)
        property real thump: 0
        property real sink: 0
        property real rise: 0
        property real hour: clock.minutes / 59
        fragmentShader: "worm.frag.qsb"

        FrameAnimation {
            running: Theme.animate
            onTriggered: {
                sand.time = (sand.time + frameTime) % 3600;
                if (sand.beats.x < 9) sand.beats = sand.beats.plus(Qt.vector4d(frameTime, frameTime, frameTime, frameTime));
            }
        }
        SequentialAnimation {
            id: thump
            NumberAnimation { target: sand; property: "thump"; to: 1; duration: 50; easing.type: Easing.InQuad }
            NumberAnimation { target: sand; property: "thump"; to: 0; duration: 220; easing.type: Easing.OutQuad }
        }
        SequentialAnimation {
            id: sink
            NumberAnimation { target: sand; property: "sink"; to: 1; duration: 350; easing.type: Easing.OutQuad }
            NumberAnimation { target: sand; property: "sink"; to: 0; duration: 900; easing.type: Easing.InOutQuad }
        }
        NumberAnimation { id: rise; target: sand; property: "rise"; to: 1; duration: 680 }
    }
}
