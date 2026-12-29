pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "search.js" as Search

// Search box over a list. Give it items with a name, and an icon if they have one; it emits chosen(item).
Overlay {
    id: root
    property var items: []
    readonly property string query: input.text
    signal endReached()
    property string prompt: ""
    signal chosen(var item)

    top: height * 0.24
    columnWidth: Math.min(620, width - 40)
    onOpened: {
        input.text = "";
        list.currentIndex = 0;
        input.forceActiveFocus();
    }
    onVisibleChanged: if (!visible) input.text = ""
    function choose(item) {
        if (!item) return;
        open = false;
        chosen(item);
    }

    TextInput {
        id: input
        width: parent.width
        horizontalAlignment: TextInput.AlignHCenter
        color: Theme.sand
        selectionColor: Theme.ibad
        clip: true
        font { family: Theme.font; pixelSize: 30; letterSpacing: 10; weight: Font.Light; capitalization: Font.AllUppercase }
        Accessible.name: root.prompt
        onTextChanged: list.currentIndex = 0
        Keys.onUpPressed: list.decrementCurrentIndex()
        Keys.onDownPressed: list.incrementCurrentIndex()
        Keys.onTabPressed: list.incrementCurrentIndex()
        Keys.onBacktabPressed: list.decrementCurrentIndex()
        onAccepted: root.choose(list.model[list.currentIndex])

        Text {
            anchors.centerIn: parent
            visible: !input.text
            text: root.prompt
            color: Theme.dust
            font: input.font
        }
    }

    Rectangle { width: parent.width; height: 1; color: Theme.spice }

    ListView {
        id: list
        width: parent.width
        height: 44 * 8
        clip: true
        onAtYEndChanged: if (atYEnd && count > 0) root.endReached()
        model: root.visible ? Search.search(root.items, input.text) : []
        highlightMoveDuration: Theme.animate ? 180 : 0
        highlight: Item {
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.alpha(Theme.spice, 0.28) }
                    GradientStop { position: 1; color: Qt.alpha(Theme.spice, 0) }
                }
            }
            Rectangle { width: 2; height: 20; anchors.verticalCenter: parent.verticalCenter; color: Theme.ibad }
        }
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            width: ListView.view.width
            height: 44
            Image {
                id: icon
                visible: row.modelData.icon !== undefined
                anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 20 }
                width: 30; height: 30
                sourceSize { width: 60; height: 60 }
                source: visible ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
            }
            Text {
                anchors { verticalCenter: parent.verticalCenter; left: icon.visible ? icon.right : parent.left; leftMargin: 20; right: parent.right }
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: row.modelData.name
                color: row.ListView.isCurrentItem ? Theme.sand : Theme.dust
                font { family: Theme.font; pixelSize: 15; letterSpacing: 2 }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: event => { if (root.moved(this, event)) list.currentIndex = row.index; }
                onClicked: root.choose(row.modelData)
            }
        }
    }

    Text {
        visible: list.count === 0
        anchors.horizontalCenter: parent.horizontalCenter
        text: "Nothing but sand"
        color: Theme.dust
        font { family: Theme.font; pixelSize: 15; letterSpacing: 2 }
    }
}
