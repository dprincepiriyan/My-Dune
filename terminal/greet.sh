#!/bin/sh
# Greets with a random picture from art/ or art/local/, then starts the shell.
# A picture's .txt holds its name on line 1 and accent colour on line 2.
root=$(dirname "$(readlink -f "$0")")/..
# Every picture is shown once before any comes back.
# shortcut: two terminals opened at the same instant can match, add flock if that happens.
seen="${XDG_STATE_HOME:-$HOME/.local/state}/my-dune/pictures"
mkdir -p "${seen%/*}" && touch "$seen"
pick() { find "$root/art" -name '*.png' | grep -vxFf "$seen" | shuf -n 1; }
pic=$(pick)
if [ -z "$pic" ]; then
    # All shown: start over, but not with the last one.
    last=$(tail -n 1 "$seen")
    echo "$last" >"$seen"
    pic=$(pick)
fi
# Only one picture, or the list cannot be written.
[ -n "$pic" ] || pic=$(find "$root/art" -name '*.png' | shuf -n 1)
echo "$pic" >>"$seen"
MY_DUNE_NAME="$(sed -n 1p "${pic%.png}.txt" 2>/dev/null)"
export MY_DUNE_NAME
color=$(sed -n 2p "${pic%.png}.txt" 2>/dev/null)
# Too narrow for picture and text side by side: stack them.
[ "$(tput cols)" -ge 72 ] && side=left || side=top
fastfetch -c "$root/terminal/fastfetch.jsonc" --kitty "$pic" --logo-width 26 --logo-position "$side" --color-keys "${color:-#d9a066}"
# zsh reads terminal/zsh/.zshrc, which loads your own and then the prompt.
ZDOTDIR="$(readlink -f "$root/terminal/zsh")"
export ZDOTDIR
exec "${SHELL:-/bin/sh}"
