# My-Dune

A Dune desktop for Arch Linux, after the Villeneuve films. [niri](https://github.com/YaLTeR/niri) manages the windows; the bar, launcher, notifications, power menu, lock screen and living dune wallpaper are written from scratch in [Quickshell](https://quickshell.org).

[![A sandworm rising from moonlit dunes. Click to watch the video.](docs/preview.jpg)](docs/my-dune.mp4)

*Click to watch, 33 seconds. Some moments are sped up or triggered for the video.*

- The desert turns from orange to moonlight at 18:00, and everything else with it.
- A sandworm surfaces when the CPU works hard.
- On the lock screen, each key beats a thumper and the right password calls the worm.
- Windows form out of blowing sand and crumble when closed; a sandstorm clears over the launcher and the lock screen.
- In study mode a worm crosses the bar for 25 minutes while notifications wait.
- On battery, all animations stop.

## Try it

```sh
sudo pacman -S --needed niri quickshell otf-montserrat kitty ttf-jetbrains-mono-nerd fastfetch imagemagick hypridle cliphist wl-clipboard polkit-gnome networkmanager blueman hyprpicker power-profiles-daemon jq hyprlock brightnessctl wireplumber upower libnotify
git clone https://github.com/dprincepiriyan/My-Dune.git ~/Projects/My-Dune
dbus-run-session niri -c ~/Projects/My-Dune/niri/config.kdl
```

`dbus-run-session` lets My-Dune show its own notifications while another desktop is running.

Run from an existing desktop, that opens My-Dune in a window and changes nothing else. The config expects the repo at `~/Projects/My-Dune`.

## Keys

Mod is Super, or Alt when running in a window. Mod+Shift+/ shows a list on screen; all of them are in `niri/config.kdl`.

| Key | Action |
|---|---|
| Mod+A or D | Launcher |
| Mod+T or Return | Terminal |
| Mod+V | Clipboard history |
| Mod+. | Emoji |
| Mod+N | Study mode |
| Mod+Ctrl+N | Do not disturb |
| Mod+Shift+N | Past notifications |
| Mod+E / B / C | Files / browser / Neovim |
| Mod+Q | Close window |
| Mod+arrows | Move focus |
| Alt+Shift+arrows | Move window |
| Mod+Ctrl+arrows | Resize |
| Mod+F, Mod+Shift+F | Maximise, fullscreen |
| Mod+Space | Float or tile |
| Mod+1 to 0 | Workspace (add Shift to send the column there) |
| Mod+Tab | Overview |
| Mod+L | Lock |
| Mod+Shift+Delete | Power menu (or click ⏻ in the top right corner) |
| Mod+Delete | Quit, even if the shell has crashed |

A few keys start apps from the author's machine (`brave`, `code`, `nautilus`, `lockin`, `hype-flow`). Change or remove them to taste.

## Use it as your desktop

```sh
sudo ~/Projects/My-Dune/session/install.sh
```

Then restart and pick My-Dune on the login screen. Other desktops stay as they are. To undo: `sudo rm /usr/share/wayland-sessions/my-dune.desktop`.

- **Lock:** after 5 minutes idle, and before every sleep. The screen turns off 30 seconds later. Times are in `session/hypridle.conf`.
- **Wi-Fi:** click it in the bar for the list of networks; choose one to join, or the connected one to leave. "Other networks" opens `nmtui` for hidden ones and company logins.
- **Bluetooth:** click it for settings. Right-click either to switch it on or off. They hide when the bar is narrower than 1200 pixels.
- **Clipboard:** history is stored unencrypted in `~/.cache/cliphist`. `cliphist wipe` clears it.

## Lock screen

Two scenes take turns: a thumper that calls the sandworm, and the Gom Jabbar's pain box. Both are `shell/lock.qml`, a program of its own. If it crashes or fails to start, the screen stays locked and hyprlock takes over.

- **Stuck on it:** press Ctrl+Alt+F3, log in, run `pkill -f shell/lock.qml`, then go back with Ctrl+Alt+F2. hyprlock is there now, and your windows are still open.
- **Always use plain hyprlock:** `touch ~/Projects/My-Dune/lock/use-plain`. Delete that file to get the scenes back.
- Three wrong passwords lock the account for 10 minutes. That is Arch's default, and the screen says so.

## Change the pictures

Each new terminal greets you with a random picture.

- **Add one:** drop any PNG into `art/`, or into `art/local/` to keep it off GitHub.
- **Remove one:** delete its file.
- **Name and accent colour:** lines 1 and 2 of a `.txt` with the same name, so `worm.txt` for `worm.png`.

## Folder icons

```sh
sh ~/Projects/My-Dune/icons/install.sh        # sh icons/install.sh undo goes back
```

Sand folders with their own symbols: a worm's maw on Downloads, a crysknife on `~/Projects`, a sietch door on Home. Needs `papirus-icon-theme` for all other icons. They show in every desktop of this user, not only My-Dune.

## Day and night

The desert is orange from 06:00 to 18:00 and moonlit from 18:00 to 06:00. The bar, menus, window borders and terminal turn from sand to silver-blue with it. The hours are in `shell/Theme.qml`.

## Wormsign

From 40% CPU a mound travels under the dunes. After 8 seconds at 90% or more the worm surfaces, and it sinks when the load drops. Charger only. The numbers are in `shell/Wallpaper.qml`.

## Goals

The bar shows the day count and today's goals from `~/.config/scripts/lockin`, if that script exists. Click it for today's list. It also sends the script's reminders. The entry hides when there is no room beside the clock.

## Study mode

Mod+N starts 25 quiet minutes: a worm crosses the bar, and when it reaches the thumper you get a break. Popups are held back meanwhile, except critical ones. Mod+Ctrl+N holds them back without a timer. Click the bar entry to stop either.

Mod+Shift+N lists the last 50 notifications; choose one to see it in full. The list lives in memory only and is gone when the bar restarts. The length is in `shell/Study.qml`.

## Tray and now playing

- **Tray:** left click opens the app, right click shows its menu. Some apps only answer to right click.
- **Now playing:** right of the clock; click to pause or resume. It hides when there is no room. The media keys control the same player.

## Battery

Animations run only while the charger is plugged in. On battery the sand stands still and the shell writes `niri/live.kdl`, which turns niri's off too.

## Test

```sh
niri validate -c niri/config.kdl
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
sh tests/lock.sh
sh tests/study.sh
sh tests/shaders.sh
```
