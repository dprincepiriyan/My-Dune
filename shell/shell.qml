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
        Bar { onLeave: powerMenu.open = true; onWifiMenu: wifi.open = true }
    }
    Launcher {}
    Clipboard {}
    Emoji {}
    History {}
    PowerMenu { id: powerMenu }
    Wifi { id: wifi }
    Osd {}
    Notifications {}
}
