import QtQuick

// A slider from 0 to 1. moved is sent while dragging, by wheel, and by the arrow keys.
Item {
    id: root
    required property string label
    property real value: 0
    property string note: Math.round(value * 100) + "%"
    property color tint: Theme.ibad
    signal moved(real to)
    signal pressedNote
    height: 34
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: label + " " + note
    function to(v) { moved(Math.max(0, Math.min(1, v))); }
    Keys.onLeftPressed: to(value - 0.05)
    Keys.onRightPressed: to(value + 0.05)

    Flyout.Label { text: root.label; color: root.activeFocus ? Theme.sand : Theme.dust }
    Flyout.Press { anchors.right: parent.right; text: root.note; onPressed: root.pressedNote() }
    Rectangle {
        id: track
        anchors { bottom: parent.bottom; bottomMargin: 5 }
        width: parent.width; height: 3
        color: Theme.dusk
        Rectangle { width: parent.width * Math.min(1, root.value); height: parent.height; color: root.tint }
        Rectangle { x: Math.min(1, root.value) * (parent.width - width); anchors.verticalCenter: parent.verticalCenter; width: 3; height: 13; color: Theme.sand }
        MouseArea {
            anchors { fill: parent; topMargin: -8; bottomMargin: -8 }
            onPressed: event => root.to(event.x / width)
            onPositionChanged: event => root.to(event.x / width)
            onWheel: event => root.to(root.value + (event.angleDelta.y > 0 ? 0.05 : -0.05))
        }
    }
}
