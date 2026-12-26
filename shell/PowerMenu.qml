import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Overlay {
    id: root
    property int current: 0
    WlrLayershell.namespace: "my-dune-power"
    top: height * 0.4
    onOpened: { current = 0; choices.forceActiveFocus(); }

    readonly property var actions: [
        { name: "Lock", command: ["sh", "-c", "pidof hyprlock || exec hyprlock"] },
        // Lock first, so the desktop is not readable on wake.
        { name: "Sleep", command: ["sh", "-c", "pidof hyprlock || { hyprlock & sleep 1; }; systemctl suspend"] },
        { name: "Log out", command: ["niri", "msg", "action", "quit", "--skip-confirmation"] },
        { name: "Restart", command: ["systemctl", "reboot"] },
        { name: "Shut down", command: ["systemctl", "poweroff"] }
    ]
    function run(index) {
        open = false;
        Quickshell.execDetached(actions[index].command);
    }

    IpcHandler {
        target: "power"
        function toggle(): void { root.open = !root.open; }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: "LEAVE THE DESERT?"
        color: Theme.dust
        font { family: Theme.font; pixelSize: 12; letterSpacing: 6; weight: Font.Medium }
    }

    Row {
        id: choices
        anchors.horizontalCenter: parent.horizontalCenter
        Keys.onLeftPressed: root.current = Math.max(0, root.current - 1)
        Keys.onRightPressed: root.current = Math.min(root.actions.length - 1, root.current + 1)
        Keys.onTabPressed: root.current = (root.current + 1) % root.actions.length
        Keys.onReturnPressed: root.run(root.current)
        Keys.onEnterPressed: root.run(root.current)

        Repeater {
            model: root.actions
            Item {
                id: choice
                required property var modelData
                required property int index
                readonly property bool active: index === root.current
                width: label.implicitWidth + 44
                height: 56
                Accessible.role: Accessible.Button
                Accessible.name: modelData.name
                Text {
                    id: label
                    anchors.centerIn: parent
                    text: choice.modelData.name.toUpperCase()
                    color: choice.active ? Theme.sand : Theme.dust
                    font { family: Theme.font; pixelSize: 16; letterSpacing: 4 }
                }
                Rectangle {
                    anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
                    width: choice.active ? label.implicitWidth : 0
                    height: 2
                    color: choice.index > 2 ? Theme.danger : Theme.ibad
                    Behavior on width { enabled: Theme.animate; NumberAnimation { duration: 300; easing.type: Easing.OutExpo } }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onPositionChanged: event => { if (root.moved(this, event)) root.current = choice.index; }
                    onClicked: root.run(choice.index)
                }
            }
        }
    }
}
