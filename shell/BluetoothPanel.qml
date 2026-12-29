pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Wayland

Flyout {
    id: root
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false
    property var tried: null // the device last chosen
    property bool failed: false
    // Connected, then paired, then the rest. Nameless devices are other people's gadgets.
    readonly property var devices: !visible || !on ? [] : [...adapter.devices.values].filter(d => d.paired || d.deviceName)
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))
    WlrLayershell.namespace: "my-dune-bluetooth"
    title: "Kindred machines"
    action: on ? "Turn off" : "Turn on"
    onActed: power()
    onOpened: { tried = null; failed = false; list.currentIndex = 0; list.forceActiveFocus(); }

    Binding { target: root.adapter; when: root.on; property: "discovering"; value: root.open }

    function power() {
        if (on) adapter.enabled = false;
        // When the radio is blocked, asking the adapter alone does nothing.
        else Quickshell.execDetached(["sh", "-c", "rfkill unblock bluetooth; sleep 0.5; bluetoothctl power on"]);
    }
    function choose(device) {
        if (!device || device.pairing || device.state === BluetoothDeviceState.Connecting) return;
        failed = false;
        tried = device;
        if (device.connected) device.disconnect();
        else if (device.paired) device.connect();
        else device.pair();
    }
    Connections {
        target: root.tried
        function onPairedChanged() {
            if (!root.tried.paired) return;
            root.failed = false;
            root.tried.trusted = true; // lets it come back by itself next time
            root.tried.connect();
        }
        function onPairingChanged() { root.failed = !root.tried.pairing && !root.tried.paired; }
        function onStateChanged() {
            if (root.tried.state === BluetoothDeviceState.Connecting) wait.trying = true;
            else if (root.tried.connected) wait.trying = false;
            else if (wait.trying) { wait.trying = false; root.failed = true; }
        }
    }
    QtObject { id: wait; property bool trying: false }

    IpcHandler {
        target: "bluetooth"
        function toggle(): void { root.open = !root.open; }
        function power(): void { root.power(); }
    }

    Flyout.Label {
        visible: list.count === 0
        text: !root.adapter ? "No Bluetooth found" : !root.on ? "Bluetooth is off" : "Searching..."
    }
    ListView {
        id: list
        width: root.innerWidth
        height: Math.min(contentHeight, 380)
        clip: true
        model: ScriptModel { values: root.devices }
        Keys.onUpPressed: decrementCurrentIndex()
        Keys.onDownPressed: incrementCurrentIndex()
        Keys.onReturnPressed: event => { if (!event.isAutoRepeat) root.choose(model.values[currentIndex]); }
        Keys.onEnterPressed: event => { if (!event.isAutoRepeat) root.choose(model.values[currentIndex]); }
        delegate: Flyout.Entry {
            id: row
            required property var modelData
            required property int index
            readonly property bool busy: modelData.pairing || modelData.state === BluetoothDeviceState.Connecting || modelData.state === BluetoothDeviceState.Disconnecting
            width: ListView.view.width
            text: modelData.name
            lit: modelData.connected
            current: ListView.isCurrentItem
            bad: root.failed && root.tried === modelData && !busy
            note: busy ? "Wait..." : bad ? "Could not connect"
                : modelData.connected ? (modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : "Connected")
                : modelData.paired ? "Saved" : "New"
            onPicked: root.choose(modelData)
            onHovered: (area, event) => { if (root.moved(area, event)) list.currentIndex = index; }
            picture: Rectangle { width: 8; height: 8; x: 4; y: 3; radius: 4; color: row.lit ? Theme.ibad : "transparent"; border { width: 1; color: row.lit ? Theme.ibad : Theme.dust } }
        }
    }
    // For devices that want a code, such as keyboards.
    Flyout.Press { text: "Other devices"; onPressed: { root.open = false; Quickshell.execDetached(["blueman-manager"]); } }
}
