#!/bin/sh
# apps/install.sh in an empty home: twice adds each line once, and undo gives back exactly what was there.
root="$(dirname "$(readlink -f "$0")")/.."
t=$(mktemp -d) && trap 'rm -rf "$t"' EXIT
export HOME="$t" XDG_CONFIG_HOME="$t/c"
mkdir -p "$t/bin" "$t/c/zen/a.Default (release)/chrome" "$t/c/nvim/lua/plugins" "$t/c/Code/User" "$t/c/gtk-4.0"
printf '#!/bin/sh\nexit 0\n' >"$t/bin/code" && cp "$t/bin/code" "$t/bin/nvim" && chmod +x "$t/bin/"*
printf '[Profile0]\nPath=b\nDefault=1\n\n[Install1]\nDefault=a.Default (release)\nLocked=1\n' >"$t/c/zen/profiles.ini"
echo '/* mine */' >"$t/c/zen/a.Default (release)/chrome/userChrome.css"
echo '/* mine */' >"$t/c/gtk-4.0/gtk.css"
echo '{ "mine": 1 }' >"$t/c/Code/User/settings.json"
echo '{}' >"$t/c/nvim/lazyvim.json"
list() { (cd "$t/c" && find . -type f -exec md5sum {} + | sort); }
before=$(list)
PATH="$t/bin:$PATH"
if ! sh "$root/apps/install.sh" >/dev/null || ! sh "$root/apps/install.sh" >/dev/null; then
    echo "FAIL install"; exit 1
fi
[ "$(grep -c my-dune/live.css "$t/c/zen/a.Default (release)/chrome/userChrome.css")" = 1 ] || {
    echo "FAIL Zen's line"; exit 1
}
[ "$(grep -c "^@import url(\"file:///.*/gtk/live.css\");$" "$t/c/gtk-4.0/gtk.css")" = 1 ] || {
    echo "FAIL the line for GNOME apps"; exit 1
}
if [ ! -r "$t/c/zen/a.Default (release)/chrome/my-dune/look.css" ] || [ ! -r "$t/c/nvim/colors/my-dune.lua" ]; then
    echo "FAIL links"; exit 1
fi
sh "$root/apps/install.sh" undo >/dev/null
if [ "$(list)" != "$before" ] || [ -L "$t/c/nvim/colors/my-dune.lua" ]; then
    echo "FAIL undo"; exit 1
fi
echo "ok   the app colours go in once and come out again"
