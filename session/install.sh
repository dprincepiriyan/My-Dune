#!/bin/sh
# Adds My-Dune to the login screen. Run with sudo. To undo: sudo rm /usr/share/wayland-sessions/my-dune.desktop
set -e
cat >/usr/share/wayland-sessions/my-dune.desktop <<END
[Desktop Entry]
Name=My-Dune
Comment=A Dune desktop on niri
Exec="$(dirname "$(readlink -f "$0")")/my-dune-session"
Type=Application
DesktopNames=niri
END
echo "My-Dune will be on the login screen after a restart."
