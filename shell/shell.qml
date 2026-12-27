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
        Bar { onLeave: powerMenu.open = true; onWifiMenu: wifiPanel.open = true }
    }
    Launcher {}
    Clipboard {}
    Emoji {}
    History {}
    PowerMenu { id: powerMenu }
    Wifi { id: wifiPanel }
    Osd {}
    Notifications {}
}
