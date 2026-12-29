import QtQuick

// A small panel hanging from the bar: a title, a text button beside it, and whatever is put inside.
Overlay {
    id: root
    default property alias body: inner.data
    property string title: ""
    property string action: ""
    property bool centred: false
    readonly property real innerWidth: inner.width
    signal acted
    shade: "transparent"
    top: 42
    columnWidth: width
    onOpened: panel.forceActiveFocus()

    component Label: Text {
        textFormat: Text.PlainText
        color: Theme.dust
        font { family: Theme.font; pixelSize: 11; weight: Font.Medium }
    }
    component Press: Label {
        signal pressed
        color: over.containsMouse ? Theme.spice : Theme.dust
        Accessible.role: Accessible.Button
        Accessible.name: text
        MouseArea { id: over; anchors { fill: parent; margins: -8 } hoverEnabled: true; onClicked: parent.pressed() }
    }
    // A row to choose: a small picture, a name and what state it is in.
    component Entry: Item {
        id: entry
        property string text
        property string note
        property bool bad: false     // the note is a problem
        property bool lit: false     // in use
        property bool current: false // selected with the keyboard or mouse
        property alias picture: slot.data
        signal picked
        signal hovered(Item area, var event)
        height: 42
        Accessible.role: Accessible.Button
        Accessible.name: entry.text + " " + entry.note
        Rectangle { visible: entry.current; width: 2; height: 18; y: 12; color: Theme.ibad }
        Item { id: slot; x: 14; y: 14; width: 18; height: 14 }
        Label {
            anchors { left: slot.right; leftMargin: 14; right: detail.left; rightMargin: 10; verticalCenter: slot.verticalCenter }
            elide: Text.ElideRight
            text: entry.text
            color: entry.current || entry.lit ? Theme.sand : Theme.dust
            font.pixelSize: 13
        }
        Label {
            id: detail
            anchors { right: parent.right; verticalCenter: slot.verticalCenter }
            text: entry.note
            color: entry.bad ? Theme.danger : Theme.dust
        }
        MouseArea {
            id: area
            width: parent.width; height: 42
            hoverEnabled: true
            onPositionChanged: event => entry.hovered(area, event)
            onClicked: entry.picked()
        }
    }

    Item {
        width: parent.width
        height: panel.height
        Rectangle {
            id: panel
            x: root.centred ? (parent.width - width) / 2 : parent.width - width - 14
            width: 340
            height: frame.height + 32
            color: Qt.alpha(Theme.ground, 0.96)
            border { width: 1; color: Theme.edge }
            MouseArea { anchors.fill: parent } // clicks here must not close the panel
            Column {
                id: frame
                x: 20; y: 16
                width: parent.width - 40
                spacing: 12
                Item {
                    width: parent.width
                    height: 16
                    Label { text: root.title.toUpperCase(); font { pixelSize: 10; letterSpacing: 3 } anchors.verticalCenter: parent.verticalCenter }
                    Press { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: root.action; onPressed: root.acted() }
                }
                Rectangle { width: parent.width; height: 1; color: Theme.spice }
                Column { id: inner; width: parent.width; spacing: 12 }
            }
        }
    }
}
