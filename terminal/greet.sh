#!/bin/sh
# Greets with art/<workspace>.png and art/<workspace>.txt (name, then colour), then starts the shell.
art=$(dirname "$(readlink -f "$0")")/../art
place=$(niri msg --json workspaces | jq -r '.[] | select(.is_focused) | .name // "" | ascii_downcase')
[ -f "$art/$place.png" ] || place=arrakeen
export MY_DUNE_NAME="$(sed -n 1p "$art/$place.txt" 2>/dev/null)"
color=$(sed -n 2p "$art/$place.txt" 2>/dev/null)
# Too narrow for picture and text side by side: stack them.
[ "$(tput cols)" -ge 72 ] && side=left || side=top
fastfetch -c "$art/../terminal/fastfetch.jsonc" --kitty "$art/$place.png" --logo-width 26 --logo-position $side --color-keys "${color:-#d9a066}"
exec "${SHELL:-/bin/sh}"
