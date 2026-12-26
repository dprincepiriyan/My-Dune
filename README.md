# My-Dune

A Dune desktop for Arch Linux, after the Villeneuve films. [niri](https://github.com/YaLTeR/niri) manages the windows; the bar, launcher and living dune wallpaper are written from scratch in [Quickshell](https://quickshell.org).

## Try it

```sh
sudo pacman -S --needed niri quickshell otf-montserrat kitty ttf-jetbrains-mono-nerd fastfetch imagemagick jq hyprlock brightnessctl wireplumber upower
git clone https://github.com/dprincepiriyan/My-Dune.git ~/Projects/My-Dune
niri -c ~/Projects/My-Dune/niri/config.kdl
```

Run from an existing desktop, that opens My-Dune in a window and changes nothing else. The config expects the repo at `~/Projects/My-Dune`.

## Keys

Mod is Super, or Alt when running in a window.

| Key | Action |
|---|---|
| Mod+D | Launcher |
| Mod+Return | Terminal |
| Mod+Q | Close window |
| Mod+H J K L or arrows | Move focus (add Shift to move the window) |
| Mod+1 to 9 | Workspace (add Shift to send the column there) |
| Mod+Tab | Overview |
| Mod+Escape | Lock |
| Mod+Shift+E | Quit |
| Mod+Shift+/ | Show every key |

## Change the characters

Each new terminal greets you with a random picture for its workspace. Pictures are matched by the start of their file name, so `tabr.png` and `tabr-eyes.png` both belong to Tabr.

- **Add one:** drop `tabr-anything.png` into `art/`, or into `art/local/` to keep it off GitHub.
- **Replace or remove one:** overwrite or delete its file.
- **Name and accent colour:** lines 1 and 2 of the `.txt` with the same name, such as `tabr-anything.txt`.

The names match the workspaces in `niri/config.kdl`. Workspaces without pictures use the Arrakeen ones.

## Battery

Animations run only while the charger is plugged in. On battery the sand stands still and the shell writes `niri/power.kdl`, which turns niri's off too.

## Test

```sh
niri validate -c niri/config.kdl
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```
