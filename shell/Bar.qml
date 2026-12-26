import QtQuick
import Quickshell

PanelWindow {
    id: bar
    required property var modelData
    screen: modelData
    anchors { top: true; left: true; right: true }
    implicitHeight: 34
    color: Theme.night

    readonly property var places: ["Arrakeen", "Tabr", "Carthag", "Caladan", "Giedi Prime", "Kaitain", "Salusa", "Ix", "Tleilax"]

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Row {
        anchors { left: parent.left; leftMargin: 10; top: parent.top; bottom: parent.bottom }
        Repeater {
            model: Niri.workspaces.filter(w => w.output === bar.screen.name)
            Item {
                id: place
                required property var modelData
                readonly property bool active: modelData.is_active
                height: parent.height
                width: label.implicitWidth + 20

                Text {
                    id: label
                    anchors.centerIn: parent
                    text: place.active ? (bar.places[place.modelData.idx - 1] ?? place.modelData.idx).toString().toUpperCase() : place.modelData.idx
                    color: place.active ? Theme.sand : hover.containsMouse ? Theme.spice : Theme.dust
                    font { family: Theme.font; pixelSize: 11; letterSpacing: place.active ? 4 : 0; weight: Font.Medium }
                }
                Rectangle {
                    anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
                    height: 2
                    width: place.active ? parent.width - 20 : 0
                    color: Theme.ibad
                    Behavior on width { enabled: Theme.animate; NumberAnimation { duration: 450; easing.type: Easing.OutExpo } }
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: Niri.focus(place.modelData.idx)
                }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: Theme.sand
        font { family: Theme.font; pixelSize: 13; letterSpacing: 6; weight: Font.Medium }
    }

    Water {
        anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
    }
}
