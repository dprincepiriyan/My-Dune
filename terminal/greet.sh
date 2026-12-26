#!/bin/sh
# Greets with a random picture for this workspace, then starts the shell.
# Pictures: art/<workspace>*.png and art/local/<workspace>*.png, each with a .txt (name, then colour).
root=$(dirname "$(readlink -f "$0")")/..
place=$(niri msg --json workspaces | jq -r '.[] | select(.is_focused) | .name // "" | ascii_downcase')
pick() { find "$root/art" -name "$1*.png" | shuf -n 1; }
pic=
[ -n "$place" ] && pic=$(pick "$place")
[ -n "$pic" ] || pic=$(pick arrakeen)
export MY_DUNE_NAME="$(sed -n 1p "${pic%.png}.txt" 2>/dev/null)"
color=$(sed -n 2p "${pic%.png}.txt" 2>/dev/null)
# Too narrow for picture and text side by side: stack them.
[ "$(tput cols)" -ge 72 ] && side=left || side=top
fastfetch -c "$root/terminal/fastfetch.jsonc" --kitty "$pic" --logo-width 26 --logo-position $side --color-keys "${color:-#d9a066}"
exec "${SHELL:-/bin/sh}"
