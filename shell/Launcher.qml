import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "search.js" as Search

Overlay {
    id: root
    WlrLayershell.namespace: "my-dune-launcher"
    top: height * 0.24
    columnWidth: Math.min(620, width - 40)

    onOpened: {
        input.text = "";
        list.currentIndex = 0;
        input.forceActiveFocus();
    }

    function launch(app) {
        if (!app) return;
        open = false;
        if (app.runInTerminal)
            Quickshell.execDetached({ command: ["kitty", "-c", Quickshell.shellPath("../terminal/kitty.conf"), ...app.command], workingDirectory: app.workingDirectory });
        else
            app.execute();
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.open = !root.open; }
    }

    TextInput {
        id: input
        width: parent.width
        horizontalAlignment: TextInput.AlignHCenter
        color: Theme.sand
        selectionColor: Theme.ibad
        clip: true
        font { family: Theme.font; pixelSize: 30; letterSpacing: 10; weight: Font.Light; capitalization: Font.AllUppercase }
        Accessible.name: "Search apps"
        onTextChanged: list.currentIndex = 0
        Keys.onUpPressed: list.decrementCurrentIndex()
        Keys.onDownPressed: list.incrementCurrentIndex()
        Keys.onTabPressed: list.incrementCurrentIndex()
        Keys.onBacktabPressed: list.decrementCurrentIndex()
        onAccepted: root.launch(list.model[list.currentIndex])

        Text {
            anchors.centerIn: parent
            visible: !input.text
            text: "Speak"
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
        model: root.visible ? Search.search(DesktopEntries.applications.values, input.text) : []
        highlightMoveDuration: Theme.animate ? 180 : 0
        highlight: Item {
            Rectangle { width: 2; height: 20; anchors.verticalCenter: parent.verticalCenter; color: Theme.ibad }
        }
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            width: ListView.view.width
            height: 44
            Text {
                anchors { verticalCenter: parent.verticalCenter; left: parent.left; leftMargin: 20; right: parent.right }
                elide: Text.ElideRight
                text: row.modelData.name
                color: row.ListView.isCurrentItem ? Theme.sand : Theme.dust
                font { family: Theme.font; pixelSize: 15; letterSpacing: 2 }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: event => { if (root.moved(this, event)) list.currentIndex = row.index; }
                onClicked: root.launch(row.modelData)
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
