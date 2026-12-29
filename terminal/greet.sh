#!/bin/sh
# Greets with a random picture from art/ or art/local/, then starts the shell.
# A picture's .txt holds its name on line 1 and accent colour on line 2.
root=$(dirname "$(readlink -f "$0")")/..
pic=$(find "$root/art" -name '*.png' | shuf -n 1)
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
