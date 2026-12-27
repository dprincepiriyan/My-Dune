import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Wayland
import "wifi.js" as Logic

// The Wi-Fi panel, hanging from the bar's right side.
Overlay {
    id: root
    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    property var networks: device?.networks.values ?? []
    property var asking: null // the network whose password is being typed
    property var failed: null
    property string why: ""
    WlrLayershell.namespace: "my-dune-wifi"
    shade: "transparent"
    top: 42
    columnWidth: width
    onOpened: { asking = null; failed = null; list.currentIndex = 0; list.forceActiveFocus(); }

    Binding { target: root.device; when: root.device !== null; property: "scannerEnabled"; value: root.open }

    function lock(network): string {
        if ([WifiSecurityType.Open, WifiSecurityType.Owe].includes(network.security)) return "open";
        return [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network.security) ? "password" : "other";
    }
    function choose(network) {
        if (!network || network.stateChanging) return;
        failed = null;
        const step = Logic.step(network, lock(network));
        asking = step === "ask" ? network : null;
        if (step === "leave") network.disconnect();
        else if (step === "join") network.connect();
        else if (step === "settings") settings();
    }
    function settings() {
        open = false;
        Quickshell.execDetached(["kitty", "-c", Quickshell.shellPath("../terminal/kitty.conf"), "--class", "my-dune-float", "nmtui", "connect"]);
    }
    function fail(network, reason) {
        failed = network;
        const lost = reason === ConnectionFailReason.WifiNetworkLost;
        if (!lost && lock(network) === "password") asking = network;
        why = lost ? "Out of reach" : reason === ConnectionFailReason.NoSecrets ? "Wrong password" : "Could not join";
    }

    IpcHandler {
        target: "wifi"
        function toggle(): void { root.open = !root.open; }
    }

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

    Item {
        width: parent.width
        height: panel.height
        Rectangle {
            id: panel
            anchors { right: parent.right; rightMargin: 14 }
            width: 340
            height: body.height + 32
            color: Qt.alpha(Theme.ground, 0.96)
            border { width: 1; color: Theme.edge }
            MouseArea { anchors.fill: parent } // clicks here must not close the panel

            Column {
                id: body
                x: 20; y: 16
                width: parent.width - 40
                spacing: 12

                Item {
                    width: parent.width
                    height: 16
                    Label { text: "VOICES ON THE WIND"; font { pixelSize: 10; letterSpacing: 3 } anchors.verticalCenter: parent.verticalCenter }
                    Press {
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        text: Networking.wifiEnabled ? "Turn off" : "Turn on"
                        onPressed: Networking.wifiEnabled = !Networking.wifiEnabled
                    }
                }
                Rectangle { width: parent.width; height: 1; color: Theme.spice }

                Label {
                    visible: list.count === 0
                    text: !root.device ? "No Wi-Fi card found" : !Networking.wifiEnabled ? "Wi-Fi is off" : "Listening..."
                }

                ListView {
                    id: list
                    width: parent.width
                    height: Math.min(contentHeight, 380)
                    clip: true
                    // Keeps the rows alive between scans, and with them a half typed password.
                    model: ScriptModel { values: root.visible && Networking.wifiEnabled ? Logic.order(root.networks) : [] }
                    Keys.onUpPressed: decrementCurrentIndex()
                    Keys.onDownPressed: incrementCurrentIndex()
                    Keys.onReturnPressed: event => { if (!event.isAutoRepeat) root.choose(currentItem?.modelData); }
                    Keys.onEnterPressed: event => { if (!event.isAutoRepeat) root.choose(currentItem?.modelData); }
                    delegate: Item {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool asked: root.asking === modelData
                        width: ListView.view.width
                        height: asked ? 84 : 42
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData.name + " " + state.text
                        Behavior on height { enabled: Theme.animate; NumberAnimation { duration: 250; easing.type: Easing.OutExpo } }
                        Connections {
                            target: row.modelData
                            function onConnectionFailed(reason) { root.fail(row.modelData, reason); }
                        }
                        Rectangle { visible: row.ListView.isCurrentItem; width: 2; height: 18; y: 12; color: Theme.ibad }
                        // Signal strength as four dunes, low to high.
                        Row {
                            id: bars
                            x: 14; y: 14
                            height: 14
                            spacing: 2
                            Repeater {
                                model: 4
                                Rectangle {
                                    required property int index
                                    anchors.bottom: parent.bottom
                                    width: 3; height: 5 + index * 3
                                    color: index >= Math.ceil(row.modelData.signalStrength * 4) ? Theme.edge : row.modelData.connected ? Theme.ibad : Theme.sand
                                }
                            }
                        }
                        Label {
                            anchors { left: bars.right; leftMargin: 14; right: state.left; rightMargin: 10; verticalCenter: bars.verticalCenter }
                            elide: Text.ElideRight
                            text: row.modelData.name
                            color: row.ListView.isCurrentItem || row.modelData.connected ? Theme.sand : Theme.dust
                            font.pixelSize: 13
                        }
                        Label {
                            id: state
                            anchors { right: parent.right; verticalCenter: bars.verticalCenter }
                            text: row.modelData.stateChanging ? "Wait..." : row.modelData.connected ? "Connected"
                                : root.failed === row.modelData ? root.why : row.modelData.known ? "Saved" : root.lock(row.modelData) === "open" ? "Open" : ""
                            color: root.failed === row.modelData && !row.modelData.stateChanging ? Theme.danger : Theme.dust
                        }
                        MouseArea {
                            width: parent.width; height: 42
                            hoverEnabled: true
                            onPositionChanged: event => { if (root.moved(this, event)) list.currentIndex = row.index; }
                            onClicked: root.choose(row.modelData)
                        }
                        Loader {
                            active: row.asked
                            x: 14; y: 44
                            width: parent.width - 14
                            sourceComponent: TextInput {
                                height: 28
                                clip: true
                                echoMode: TextInput.Password
                                color: Theme.sand
                                selectionColor: Theme.ibad
                                font { family: Theme.font; pixelSize: 13 }
                                Accessible.name: "Password for " + row.modelData.name
                                Component.onCompleted: forceActiveFocus()
                                Component.onDestruction: list.forceActiveFocus()
                                // Not onAccepted: that lets the key through to the list, which would act on its own row.
                                Keys.onReturnPressed: join()
                                Keys.onEnterPressed: join()
                                function join() {
                                    // The shortest password Wi-Fi allows.
                                    if (text.length < 8) { root.failed = row.modelData; root.why = "8 letters or more"; return; }
                                    root.failed = null;
                                    root.asking = null;
                                    row.modelData.connectWithPsk(text);
                                }
                                Label { visible: !parent.text; text: "Password, then Enter"; font.pixelSize: 13 }
                                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.ibad }
                            }
                        }
                    }
                }

                Press { text: "Other networks"; onPressed: root.settings() }
            }
        }
    }
}
