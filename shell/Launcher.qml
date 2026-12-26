import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "search.js" as Search

PanelWindow {
    id: root
    property bool open: false
    property var mouse: null
    visible: veil.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "my-dune-launcher"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    // Opens opaque: niri throttles a surface whose first frame is transparent, so a fade-in stalls.
    onOpenChanged: {
        fade.stop();
        if (open) {
            veil.opacity = 1;
            input.text = "";
            list.currentIndex = 0;
            mouse = null;
            input.forceActiveFocus();
            if (Theme.animate) rise.restart();
        } else if (Theme.animate) {
            fade.start();
        } else {
            veil.opacity = 0;
        }
    }
    NumberAnimation { id: fade; target: veil; property: "opacity"; to: 0; duration: 250; easing.type: Easing.OutQuad }
    NumberAnimation { id: rise; target: lift; property: "y"; from: 40; to: 0; duration: 450; easing.type: Easing.OutExpo }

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

    Rectangle {
        id: veil
        anchors.fill: parent
        color: "#d014100c"
        opacity: 0

        MouseArea { anchors.fill: parent; onClicked: root.open = false }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.24
            width: Math.min(620, parent.width - 40)
            spacing: 24
            transform: Translate { id: lift }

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
                Keys.onEscapePressed: root.open = false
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
                        // A mouse that is only resting here must not steal the selection.
                        onPositionChanged: event => {
                            const at = mapToItem(veil, event.x, event.y);
                            if (root.mouse && (at.x !== root.mouse.x || at.y !== root.mouse.y)) list.currentIndex = row.index;
                            root.mouse = at;
                        }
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
    }
}
