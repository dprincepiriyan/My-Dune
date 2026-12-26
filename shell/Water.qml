import QtQuick
import Quickshell.Services.UPower

// Battery as a stillsuit reserve.
Row {
    id: root
    readonly property var battery: UPower.displayDevice
    readonly property real level: battery.percentage
    readonly property bool low: UPower.onBattery && level <= 0.2
    visible: battery.isLaptopBattery
    spacing: 10

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: (root.low ? "LOW WATER  " : "") + Math.round(root.level * 100) + "%"
        color: root.low ? Theme.danger : Theme.sand
        font { family: Theme.font; pixelSize: 11; letterSpacing: 2; weight: Font.Medium }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 54; height: 16
        color: Theme.dusk
        border { width: 1; color: root.low ? Theme.danger : Theme.dust }

        Canvas {
            id: water
            anchors { fill: parent; margins: 2 }
            property real phase: 0
            property real level: root.level
            property color fill: root.low ? Theme.danger : Theme.ibad
            onLevelChanged: requestPaint()
            onFillChanged: requestPaint()
            onPhaseChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                c.reset();
                c.fillStyle = fill;
                c.beginPath();
                c.moveTo(0, 0);
                const edge = width * level;
                for (let y = 0; y <= height; y++)
                    c.lineTo(edge + (level < 0.97 ? 1.2 * Math.sin(y / 3 + phase) : 0), y);
                c.lineTo(0, height);
                c.fill();
            }
            // 15 fps is enough for a ripple this small and keeps the GPU asleep.
            Timer {
                interval: 66; repeat: true
                running: Theme.animate && root.visible && root.level < 0.97
                onTriggered: water.phase = (water.phase + 0.2) % (2 * Math.PI)
            }
        }
    }
}
