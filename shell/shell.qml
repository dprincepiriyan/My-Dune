//@ pragma IconTheme Papirus-Dark
//@ pragma Env __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json
// Without the line above Nvidia's driver is loaded too, 10 MB for nothing. Remove it if Nvidia drives your screen.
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
