import QtQuick

// Study mode along the bottom of the bar: a worm on its way to a thumper.
Item {
    id: root
    visible: Study.running
    height: 14

    Rectangle { anchors { right: parent.right; rightMargin: 9; bottom: parent.bottom } width: 2; height: 12; color: Theme.sand }
    Rectangle {
        anchors { right: parent.right; rightMargin: 7; bottom: parent.bottom }
        // The weight drops once a second.
        anchors.bottomMargin: Theme.animate && Math.round(Study.left / 1000) % 2 ? 3 : 7
        Behavior on anchors.bottomMargin {
            enabled: Theme.animate && root.visible
            NumberAnimation { duration: 170; easing.type: Easing.OutQuad }
        }
        width: 6; height: 4
        color: Theme.spice
    }
    Canvas {
        id: worm
        property real phase: 0
        property color skin: Theme.spice
        width: 96
        height: parent.height
        x: (root.width - width - 12) * Study.progress
        Behavior on x {
            enabled: Theme.animate && root.visible
            SmoothedAnimation { velocity: -1; duration: 1000; reversingMode: SmoothedAnimation.Immediate }
        }
        onPhaseChanged: requestPaint()
        onSkinChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.reset();
            c.fillStyle = skin;
            // Humps rolling backwards, highest near the head, sinking into the sand at both ends.
            c.beginPath();
            c.moveTo(0, height);
            for (let i = 0; i <= width; i += 2) {
                const at = i / width;
                const hump = 0.55 + 0.45 * Math.sin(at * 16 + phase);
                c.lineTo(i, height - 10 * hump * Math.pow(at, 0.7) * Math.min(1, (1 - at) * 9));
            }
            c.lineTo(width, height);
            c.fill();
        }
        NumberAnimation on phase {
            from: 0
            to: 2 * Math.PI
            duration: 1659
            loops: Animation.Infinite
            running: Theme.animate && root.visible
        }
    }
}
