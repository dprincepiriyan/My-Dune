#!/bin/sh
# Gives Files and other modern GNOME apps the Dune colours, by one line at the top of your gtk.css. To undo: gtk/install.sh undo
set -e
css="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-4.0/gtk.css"
line="@import url(\"file://$(dirname "$(readlink -f "$0")")/live.css\");"
mkdir -p "$(dirname "$css")" && touch "$css"
new=$(mktemp) && trap 'rm -f "$new"' EXIT
{
    [ "$1" = undo ] || echo "$line"
    grep -vxF "$line" "$css" || true
} >"$new"
cat "$new" >"$css"
