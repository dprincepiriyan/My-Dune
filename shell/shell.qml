//@ pragma IconTheme Papirus-Dark
import Quickshell

ShellRoot {
    Sync {}
    Variants {
        model: Quickshell.screens
        Wallpaper {}
    }
    Variants {
        model: Quickshell.screens
        Bar {
            onLeave: powerMenu.open = true
            onWifiMenu: wifiPanel.open = true
            onBluetoothMenu: bluetoothPanel.open = true
            onBluetoothPower: bluetoothPanel.power()
            onControlsMenu: controlsPanel.open = true
            onCalendarMenu: calendarPanel.open = true
        }
    }
    Variants {
        model: Quickshell.screens
        Dusk {}
    }
    Launcher {}
    Clipboard {}
    Emoji {}
    History {}
    PowerMenu { id: powerMenu }
    Wifi { id: wifiPanel }
    BluetoothPanel { id: bluetoothPanel }
    Controls { id: controlsPanel }
    Calendar { id: calendarPanel }
    Thirst {}
    Osd {}
    Notifications {}
}
