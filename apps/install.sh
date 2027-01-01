#!/bin/sh
# Gives Files and other modern GNOME apps, Zen, VS Code and Neovim the Dune colours, whichever of them you have. To undo: apps/install.sh undo
set -e
here=$(dirname "$(readlink -f "$0")")
config="${XDG_CONFIG_HOME:-$HOME/.config}"
tmp=$(mktemp -d) && trap 'rm -rf "$tmp"' EXIT

# first FILE LINE: puts a line at the top of a file, or takes it out again on undo.
first() {
    touch "$1"
    {
        [ "$undo" ] || echo "$2"
        grep -vxF "$2" "$1" || true
    } >"$tmp/file"
    cat "$tmp/file" >"$1"
    [ -s "$1" ] || rm "$1"
}
[ "$1" = undo ] && undo=1 || undo=

# Files and other GNOME apps: one line in your gtk.css. No colours unless My-Dune runs.
mkdir -p "$config/gtk-4.0"
first "$config/gtk-4.0/gtk.css" "@import url(\"file://$(dirname "$here")/gtk/live.css\");"

# Zen: colours in the profile it starts with, and the setting that lets it read them. No colours unless My-Dune runs.
for root in "$config/zen" "$HOME/.zen"; do
    profile=$(sed -n '/^\[Install/,/^\[[^I]/s/^Default=//p' "$root/profiles.ini" 2>/dev/null | head -n 1)
    [ -n "$profile" ] && [ -d "$root/$profile" ] || continue
    mkdir -p "$root/$profile/chrome"
    # Through a link, because pages may only load styles from inside the profile.
    if [ "$undo" ]; then rm -f "$root/$profile/chrome/my-dune"; else ln -sfn "$here/zen" "$root/$profile/chrome/my-dune"; fi
    for css in userChrome userContent; do first "$root/$profile/chrome/$css.css" '@import url("my-dune/live.css");'; done
    first "$root/$profile/user.js" 'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
    echo "Zen: restart it to see the change"
done

# VS Code: a real extension, because it ignores folders that it did not install itself.
if command -v code >/dev/null; then
    settings="$config/Code/User/settings.json"
    ours='{ "workbench.colorTheme": "My-Dune" }'
    if [ "$undo" ]; then
        code --uninstall-extension my-dune.my-dune || true
        [ "$(cat "$settings" 2>/dev/null)" != "$ours" ] || rm "$settings"
    else
        mkdir "$tmp/extension" && cp "$here/code/package.json" "$here/code/day.json" "$tmp/extension/"
        sed 's/#14100c/#0b0f18/g; s/#1c1610/#111724/g; s/#2a2018/#1a2230/g; s/#4a3a2a/#2c3a50/g; s/#6b5a44/#4a5a72/g; s/#8a7760/#6b7b94/g; s/#7d6a54/#5f6f88/g; s/#a08a6e/#8292ab/g; s/#e6d5b8/#d5deec/g; s/#d9772f/#9db8dc/g; s/#f0c890/#e0dcc0/g; s/"My-Dune"/"My-Dune Night"/' \
            "$here/code/day.json" >"$tmp/extension/night.json"
        echo '<?xml version="1.0"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="json" ContentType="application/json"/><Default Extension="vsixmanifest" ContentType="text/xml"/></Types>' >"$tmp/[Content_Types].xml"
        echo '<?xml version="1.0"?><PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011"><Metadata><Identity Language="en-US" Id="my-dune" Version="1.0.0" Publisher="my-dune"/><DisplayName>My-Dune</DisplayName></Metadata><Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation><Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json"/></Assets></PackageManifest>' >"$tmp/extension.vsixmanifest"
        (cd "$tmp" && bsdtar --format zip -cf my-dune.vsix extension extension.vsixmanifest '[Content_Types].xml')
        code --install-extension "$tmp/my-dune.vsix" --force
        # Settings of your own are left alone.
        if [ "$(cat "$settings" 2>/dev/null)" = "$ours" ]; then
            :
        elif [ -e "$settings" ]; then
            echo "VS Code: choose My-Dune with Ctrl+K Ctrl+T"
        else mkdir -p "$(dirname "$settings")" && echo "$ours" >"$settings"; fi
    fi
fi

# Neovim: a colorscheme called my-dune, and LazyVim is told to use it.
if command -v nvim >/dev/null; then
    scheme="$config/nvim/colors/my-dune.lua"
    lazy="$config/nvim/lua/plugins/my-dune.lua"
    if [ "$undo" ]; then
        rm -f "$scheme" "$lazy"
    else
        mkdir -p "$config/nvim/colors" && ln -sf "$here/nvim/my-dune.lua" "$scheme"
        if [ -e "$config/nvim/lazyvim.json" ]; then
            echo 'return { { "LazyVim/LazyVim", opts = { colorscheme = "my-dune" } } }' >"$lazy"
        else echo "Neovim: put  vim.cmd.colorscheme('my-dune')  in your init.lua"; fi
    fi
fi
