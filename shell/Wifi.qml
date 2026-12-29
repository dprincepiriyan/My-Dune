pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Wayland
import "wifi.js" as Logic

Flyout {
    id: root
    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    property var networks: device?.networks.values ?? []
    property var asking: null // the network whose password is being typed
    property var failed: null
    property string why: ""
    WlrLayershell.namespace: "my-dune-wifi"
    title: "Voices on the wind"
    action: Networking.wifiEnabled ? "Turn off" : "Turn on"
    onActed: Networking.wifiEnabled = !Networking.wifiEnabled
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

    Flyout.Label {
        visible: list.count === 0
        text: !root.device ? "No Wi-Fi card found" : !Networking.wifiEnabled ? "Wi-Fi is off" : "Listening..."
    }

    ListView {
        id: list
        width: root.innerWidth
        height: Math.min(contentHeight, 380)
        clip: true
        // Keeps the rows alive between scans, and with them a half typed password.
        model: ScriptModel { values: root.visible && Networking.wifiEnabled ? Logic.order(root.networks) : [] }
        Keys.onUpPressed: decrementCurrentIndex()
        Keys.onDownPressed: incrementCurrentIndex()
        Keys.onReturnPressed: event => { if (!event.isAutoRepeat) root.choose(model.values[currentIndex]); }
        Keys.onEnterPressed: event => { if (!event.isAutoRepeat) root.choose(model.values[currentIndex]); }
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool asked: root.asking === modelData
            width: ListView.view.width
            height: asked ? 84 : 42
            Behavior on height { enabled: Theme.animate; NumberAnimation { duration: 250; easing.type: Easing.OutExpo } }
            Connections {
                target: row.modelData
                function onConnectionFailed(reason) { root.fail(row.modelData, reason); }
            }
            Flyout.Entry {
                width: parent.width
                text: row.modelData.name
                lit: row.modelData.connected
                current: row.ListView.isCurrentItem
                bad: root.failed === row.modelData && !row.modelData.stateChanging
                note: row.modelData.stateChanging ? "Wait..." : row.modelData.connected ? "Connected"
                    : bad ? root.why : row.modelData.known ? "Saved" : root.lock(row.modelData) === "open" ? "Open" : ""
                onPicked: root.choose(row.modelData)
                onHovered: (area, event) => { if (root.moved(area, event)) list.currentIndex = row.index; }
                // Signal strength as four dunes, low to high.
                picture: Row {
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
                    Flyout.Label { visible: !parent.text; text: "Password, then Enter"; font.pixelSize: 13 }
                    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.ibad }
                }
            }
        }
    }

    Flyout.Press { text: "Other networks"; onPressed: root.settings() }
}
