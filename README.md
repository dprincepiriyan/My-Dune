# My-Dune

A Dune desktop for Arch Linux, after the Villeneuve films. [niri](https://github.com/YaLTeR/niri) manages the windows; the bar, launcher, notifications, power menu, lock screen and living dune wallpaper are written from scratch in [Quickshell](https://quickshell.org).

[![A sandworm rising from moonlit dunes. Click to watch the video.](docs/preview.jpg)](docs/my-dune.mp4)

_Click to watch, 54 seconds. Some moments are sped up or triggered for the video, and the study hours are made up._

- The desert turns from orange to moonlight at 18:00, and everything else with it.
- A sandworm surfaces when the CPU works hard.
- On the lock screen, each key beats a thumper and the right password calls the worm.
- Windows form out of blowing sand and crumble when closed; a sandstorm clears over the launcher and the lock screen.
- A screenshot flares like a shield, then blows away as sand.
- Folders, the window switcher, the calendar and the sound and brightness panel wear the same colours.
- In study mode a worm crosses the bar for 25 minutes while notifications wait.
- On battery, all animations stop.

## Try it

```sh
sudo pacman -S --needed git niri xwayland-satellite xdg-desktop-portal-gnome quickshell papirus-icon-theme otf-montserrat kitty ttf-jetbrains-mono-nerd fastfetch imagemagick hypridle grim cliphist wl-clipboard polkit-gnome networkmanager blueman bluez-utils hyprpicker power-profiles-daemon jq hyprlock brightnessctl wireplumber upower libnotify pipewire-audio pipewire-pulse
sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon
git clone https://github.com/dprincepiriyan/My-Dune.git ~/Projects/My-Dune
~/Projects/My-Dune/session/my-dune-session --preview
```

The second line turns on Wi-Fi, Bluetooth and power modes. If something else runs your network, such as `iwd` or `dhcpcd`, turn that off first or leave NetworkManager out.

`dbus-run-session` lets My-Dune show its own notifications while another desktop is running.

From any checkout, run `./session/my-dune-session --preview` to open My-Dune in a window.

## Keys

Mod is Super, or Alt when running in a window. Mod+Shift+/ shows a list on screen; all of them are in `niri/config.kdl`.

| Key                | Action                                                 |
| ------------------ | ------------------------------------------------------ |
| Mod+A or D         | Launcher                                               |
| Mod+T or Return    | Terminal                                               |
| Mod+V              | Clipboard history                                      |
| Mod+.              | Emoji                                                  |
| Mod+N              | Study mode                                             |
| Mod+Ctrl+N         | Do not disturb                                         |
| Mod+Shift+N        | Past notifications                                     |
| Mod+E / B / C      | Files / browser / Neovim                               |
| Mod+Z              | Zen                                                    |
| Mod+Q              | Close window                                           |
| Mod+arrows         | Move focus                                             |
| Alt+Shift+arrows   | Move window                                            |
| Mod+Ctrl+arrows    | Resize                                                 |
| Mod+F, Mod+Shift+F | Maximise, fullscreen                                   |
| Mod+Space          | Float or tile                                          |
| Mod+1 to 0         | Workspace (add Shift to send the column there)         |
| Alt+Tab            | Switch windows, with live previews (Alt+` for one app) |
| Mod+Tab            | Overview                                               |
| Print, Ctrl+Print  | Screenshot of an area, of everything                   |
| Mod+L              | Lock                                                   |
| Mod+Shift+Delete   | Power menu (or click ⏻ in the top right corner)        |
| Mod+Delete         | Quit, even if the shell has crashed                    |

A few keys start apps from the author's machine (`brave`, `zen-browser`, `code`, `nautilus`, `lockin`, `hype-flow`). Change or remove them to taste.

## Use it as your desktop

```sh
sudo ~/Projects/My-Dune/session/install.sh
```

Then restart and pick My-Dune on the login screen. Other desktops stay as they are. To undo: `sudo rm /usr/share/wayland-sessions/my-dune.desktop`.

- **Lock:** after 5 minutes idle and on sleep requests. The screen turns off 30 seconds later. Times are in `session/hypridle.conf`. The sleep shortcuts and power menu wait up to 12 seconds for lock confirmation and cancel on timeout. For lid events, logind controls the maximum delay.
- **Wi-Fi:** click it in the bar for the list of networks; choose one to join, or the connected one to leave. "Other networks" opens `nmtui` for hidden ones and company logins.
- **Bluetooth:** click it to connect, disconnect or pair. "Other devices" opens `blueman-manager` for ones that want a code, such as keyboards.
- Right-click either to switch it on or off. They hide when the bar is narrower than 1200 pixels.
- **Sound, brightness and power mode:** click the battery. Click a percentage to mute.
- **Keep the screen on:** click the eye next to ⏻. While it is blue, the screen does not lock or turn off by itself. Mod+L and sleep still lock. It is off again after a restart.
- **Calendar and weather:** click the clock. The weather stays off until you type a city there; the city then goes to [open-meteo.com](https://open-meteo.com), and is kept in `~/.config/my-dune/city`. Delete that file to stop.
- **Clipboard:** history is stored unencrypted in `~/.cache/cliphist`. `cliphist wipe` clears it.

## Lock screen

Two scenes take turns: a thumper that calls the sandworm, and the Gom Jabbar's pain box. Both are `shell/lock.qml`, a program of its own. If it crashes or fails to start, the launcher starts hyprlock and waits for its lock confirmation before reporting readiness.

- **Stuck on it:** press Ctrl+Alt+F3, log in, run `pkill -f shell/lock.qml`, then go back with Ctrl+Alt+F2. hyprlock is there now, and your windows are still open.
- **Always use plain hyprlock:** `touch ~/Projects/My-Dune/lock/use-plain`. Delete that file to get the scenes back.
- Three wrong passwords lock the account for 10 minutes. That is Arch's default, and the screen says so.

## Change the pictures

Each new terminal greets you with a different picture; all are shown once before any repeats.

- **Add one:** drop any PNG into `art/`, or into `art/local/` to keep it off GitHub.
- **Remove one:** delete its file.
- **Name and accent colour:** lines 1 and 2 of a `.txt` with the same name, so `worm.txt` for `worm.png`.

## Folder icons and cursor

```sh
sh ~/Projects/My-Dune/icons/install.sh        # sh icons/install.sh undo goes back
```

Sand folders with their own symbols: a worm's maw on Downloads, a crysknife on `~/Projects`, a sietch door on Home. All other icons are Papirus. They show in every desktop of this user, not only My-Dune.

The cursor becomes a crysknife that turns blue over links, and a worm's mouth while something loads. Its size is in `niri/config.kdl`; to change a drawing, edit and run `icons/cursor.py` (needs `librsvg`), then install again.

## Screenshots

Print freezes the screen. Drag over an area, then:

- **C** copies, **Space**, **S** or Enter saves to `~/Pictures/Screenshots` and copies, **D** draws, Ctrl+Z undoes a line, Escape cancels.
- Enter without dragging takes everything.

A shield flares over the picture and it blows away as sand. The tool is `shell/shot.qml`, a program of its own; if it fails, niri's own screenshot tool opens.

## App colours

```sh
sh ~/Projects/My-Dune/apps/install.sh         # sh apps/install.sh undo goes back
```

Files and other modern GNOME apps take the sand or moonlight colours, only while My-Dune runs. An app that is already open changes when you next start it. The colours are in `gtk/day.css` and `gtk/night.css`.

The same for Zen, VS Code and Neovim. Zen follows day and night while My-Dune runs, from its next start. VS Code gets two themes, My-Dune and My-Dune Night (Ctrl+K Ctrl+T). Neovim gets the colorscheme `my-dune`, day or night by the hour it starts; LazyVim is set to use it.

## Sounds

A thumper for popups, wind when the screen locks and a tick for the volume. Off until you turn on "Desert sounds" in the panel behind the battery. `sounds/make.sh` makes them.

## Prompt

Terminals opened by My-Dune load your own `~/.zshrc`, then `terminal/zsh/.zshrc`, which gives powerlevel10k slopes like dunes. Other terminals are unchanged.

## Day and night

The desert is orange from 06:00 to 18:00 and moonlit from 18:00 to 06:00. The bar, menus, window borders and terminal turn from sand to silver-blue with it. The hours are in `shell/Theme.qml`. A sandstorm crosses the screen at the change, though never over a full-screen window.

An empty workspace shows the time, the date and a line for the day. The lines are in `shell/Saying.qml`.

## Wormsign

From 40% CPU a mound travels under the dunes. After 8 seconds at 90% or more the worm surfaces, and it sinks when the load drops. Charger only. The numbers are in `shell/Wallpaper.qml`.

The wallpaper pauses on each fully covered screen. Only the cached dune background is capped at 3.7 megapixels. Moving sand and lettering render at native resolution.

## Goals

The bar shows the day count and today's goals from `~/.config/scripts/lockin`, if that script exists. Click it for today's list. It also sends the script's reminders. The entry hides when there is no room beside the clock.

## Study mode

Mod+N starts 25 quiet minutes: a worm crosses the bar, and when it reaches the thumper you get a break. Popups are held back meanwhile, except critical ones. Mod+Ctrl+N holds them back without a timer. Click the bar entry to stop either.

Mod+Shift+N lists the last 50 notifications. Choose one to open the saved text. The list lives in memory until the bar restarts. History uses up to 256 KiB of serialized text and keeps up to 16,384 characters per message. The queue keeps up to 50 pending popups, expiring the oldest noncritical ones first.

Each finished session is written to `~/.local/state/my-dune/study`. The calendar marks those days with spice and shows the hours this week and the days in a row. A session you stop early does not count.

## Tray and now playing

- **Tray:** left click opens the app, right click shows its menu. Some apps only answer to right click.
- **Now playing:** right of the clock; click to pause or resume. It hides when there is no room. The media keys control the same player.

## Battery

Animations run only while the charger is plugged in. On battery the sand stands still and the shell writes `niri/live.kdl`, which turns niri's off too.

From 20% down the edges of the screen crack like dry ground, wider as it empties, with a warning at 20% and 10%.

## Test

```sh
niri validate -c niri/config.kdl
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
sh tests/lock.sh
sh tests/study.sh
sh tests/session.sh
sh tests/lifecycle.sh
sh tests/apps.sh
sh tests/shaders.sh
sh tests/greet.sh
```

## License

[MIT](LICENSE). This is a fan project: Dune, its names and its characters belong to their owners.
