# My-Dune

A Dune desktop for Arch Linux, after the Villeneuve films. [niri](https://github.com/YaLTeR/niri) manages the windows; the bar, launcher, notifications, power menu and living dune wallpaper are written from scratch in [Quickshell](https://quickshell.org).

## Try it

```sh
sudo pacman -S --needed niri quickshell otf-montserrat kitty ttf-jetbrains-mono-nerd fastfetch imagemagick hypridle cliphist wl-clipboard polkit-gnome networkmanager blueman hyprlock brightnessctl wireplumber upower
git clone https://github.com/dprincepiriyan/My-Dune.git ~/Projects/My-Dune
dbus-run-session niri -c ~/Projects/My-Dune/niri/config.kdl
```

`dbus-run-session` lets My-Dune show its own notifications while another desktop is running.

Run from an existing desktop, that opens My-Dune in a window and changes nothing else. The config expects the repo at `~/Projects/My-Dune`.

## Keys

Mod is Super, or Alt when running in a window.

| Key | Action |
|---|---|
| Mod+D | Launcher |
| Mod+Return | Terminal |
| Mod+C | Clipboard history |
| Mod+Q | Close window |
| Mod+H J K L or arrows | Move focus (add Shift to move the window) |
| Mod+1 to 9 | Workspace (add Shift to send the column there) |
| Mod+Tab | Overview |
| Mod+Escape | Lock |
| Mod+Shift+E | Power menu: lock, sleep, log out, restart, shut down |
| Ctrl+Alt+Delete | Quit, even if the shell has crashed |
| Mod+Shift+/ | Show every key |

## Use it as your desktop

```sh
sudo ~/Projects/My-Dune/session/install.sh
```

Then log out and pick My-Dune on the login screen. Other desktops stay as they are. To undo: `sudo rm /usr/share/wayland-sessions/my-dune.desktop`.

- **Lock:** after 5 minutes idle, and before every sleep. The screen turns off 30 seconds later. Times are in `session/hypridle.conf`.
- **Wi-Fi and Bluetooth:** click them in the bar for settings, right-click to switch them on or off. They hide when the bar is narrower than 1200 pixels.
- **Clipboard:** history is stored unencrypted in `~/.cache/cliphist`. `cliphist wipe` clears it.

## Change the pictures

Each new terminal greets you with a random picture.

- **Add one:** drop any PNG into `art/`, or into `art/local/` to keep it off GitHub.
- **Remove one:** delete its file.
- **Name and accent colour:** lines 1 and 2 of a `.txt` with the same name, so `worm.txt` for `worm.png`.

## Day and night

The desert is orange from 06:00 to 18:00 and moonlit from 18:00 to 06:00. The bar, menus, window borders and terminal turn from sand to silver-blue with it. The hours are in `shell/Theme.qml`.

## Battery

Animations run only while the charger is plugged in. On battery the sand stands still and the shell writes `niri/live.kdl`, which turns niri's off too.

## Test

```sh
niri validate -c niri/config.kdl
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
