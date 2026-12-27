import Quickshell

ShellRoot {
    Sync {}
    Variants {
        model: Quickshell.screens
        Wallpaper {}
    }
    Variants {
        model: Quickshell.screens
        Bar { onLeave: powerMenu.open = true }
    }
    Launcher {}
    Clipboard {}
    Emoji {}
    History {}
    PowerMenu { id: powerMenu }
    Osd {}
    Notifications {}
}
