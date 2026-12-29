#!/bin/sh
# Draws the Dune folders into ~/.local/share/icons/My-Dune and switches to them. Everything else stays Papirus.
# To undo: icons/install.sh undo
set -e
theme="$HOME/.local/share/icons/My-Dune"
if [ "$1" = undo ]; then
    [ "$(gsettings get org.gnome.desktop.interface icon-theme)" != "'My-Dune'" ] || gsettings set org.gnome.desktop.interface icon-theme Papirus-Dark
    [ ! -d "$HOME/Projects" ] || gio set -d "$HOME/Projects" metadata::custom-icon-name
    [ "$(gsettings get org.gnome.desktop.interface cursor-theme)" != "'My-Dune'" ] || gsettings set org.gnome.desktop.interface cursor-theme "$(cat "$theme/cursor-before" 2>/dev/null || echo Adwaita)"
    rm -rf "$theme"
    exit
fi
mkdir -p "$theme/places"
cat >"$theme/index.theme" <<END
[Icon Theme]
Name=My-Dune
Inherits=Papirus-Dark,Papirus,Adwaita,hicolor
Directories=places
[places]
Context=Places
Size=64
MinSize=16
MaxSize=512
Type=Scalable
END

# folder NAME SYMBOL: a folder of sand with a symbol pressed into it. The symbol is centred on 32,36.
folder() {
    cat >"$theme/places/$1.svg" <<END
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
<defs>
<linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ecc48c"/><stop offset="1" stop-color="#d08a48"/></linearGradient>
<clipPath id="c"><rect x="4" y="18" width="56" height="38" rx="3"/></clipPath>
</defs>
<path fill="#8a4f24" d="M4 11a3 3 0 0 1 3-3h15c4 0 5 5 9 5h26a3 3 0 0 1 3 3v30H4z"/>
<rect x="4" y="19" width="56" height="38" rx="3" opacity=".25"/>
<g clip-path="url(#c)">
<rect x="4" y="18" width="56" height="38" fill="url(#s)"/>
<path fill="#c27a3b" d="M4 48c12-1 18-7 27-7 10 0 17 6 29 4v11H4z"/>
<path fill="#a9622c" d="M31 41c10 0 17 6 29 4v11H42c-2-7-6-12-11-15z"/>
<rect x="4" y="18" width="56" height="1" fill="#fff" opacity=".35"/>
</g>
<g fill="#43230f" stroke="#43230f" stroke-width="0" stroke-linecap="round" stroke-linejoin="round">$2</g>
</svg>
END
}

folder folder ''
for name in folder-open folder-drag-accept folder-visiting inode-directory; do ln -sf folder.svg "$theme/places/$name.svg"; done

# the worm's maw
teeth=$(for a in 0 36 72 108 144 180 216 252 288 324; do printf '<path transform="rotate(%s 32 35)" d="M30.300 25.200h3.400L32 31z" fill="#fbf0d8"/>' $a; done)
folder folder-download "<path d=\"M16 51c0-4 1-9 3-13a14 14 0 1 1 26 0c2 4 3 9 3 13z\"/><circle cx=\"32\" cy=\"35\" r=\"11\" fill=\"#a9622c\"/><circle cx=\"32\" cy=\"35\" r=\"9.500\"/>$teeth"
# a crysknife
folder folder-projects '<path fill="#fbf0d8" stroke-width="1.500" d="M45 23c-1 10-7 17-15 20l-4-4c5-8 11-14 19-16z"/><path fill="none" stroke-width="4.500" d="M26.500 41.500L20 48"/><path fill="none" stroke-width="3" d="M24 37l7 7"/>'
# a sietch door in the rock
folder user-home '<path d="M15 48c0-8 2-10 5-14 2-4 4-10 12-10s10 5 12 10c3 4 5 6 5 14z"/><circle cx="32" cy="38" r="8" fill="#ecc48c"/><path fill="none" stroke-width="1.800" d="M32 30v16M24 38h16M26.300 32.300l11.400 11.400M37.700 32.300L26.300 43.700"/><circle cx="32" cy="38" r="2.800"/>'
# an ornithopter
folder folder-videos '<path d="M29 29c0-3 1.500-5 3-5s3 2 3 5l-1 9 .600 11h-5.200L30 38z"/><path fill="none" stroke-width="2.600" d="M30 31L13 25M34 31l17-6M30 34l-16 4M34 34l16 4"/>'
# a thumper calling
folder folder-music '<path d="M30 28h4v20l-2 3-2-3zM27 24h10v5H27z"/><path fill="none" stroke-width="2" d="M24 35c-3 3-3 7 0 10M40 35c3 3 3 7 0 10M19 32c-5 5-5 11 0 16M45 32c5 5 5 11 0 16"/>'
# two moons over the dunes
folder folder-pictures '<circle cx="27" cy="32" r="7"/><circle cx="41" cy="28" r="3.500"/><path d="M14 49c8-1 11-7 18-7s10 5 18 7z"/>'
# an open book of sayings
folder folder-documents '<path d="M31 29c-4-3-9-3-14-2v19c5-1 10-1 14 2zM33 29c4-3 9-3 14-2v19c-5-1-10-1-14 2z"/><path fill="none" stroke="#ecc48c" stroke-width="1.500" d="M20.500 32c2.500-.300 5 0 7.500 1M20.500 36.500c2.500-.300 5 0 7.500 1M43.500 32c-2.500-.300-5 0-7.500 1M43.500 36.500c-2.500-.300-5 0-7.500 1"/>'
# the palace of Arrakeen
folder user-desktop '<path d="M14 48l3-7h30l3 7zM19 39l3-7h20l3 7zM24.500 30l3-7h9l3 7z"/>'
# water, shared by the tribe
folder folder-publicshare '<path d="M32 23c5 7 9 11 9 16.500a9 9 0 0 1-18 0C23 34 27 30 32 23z"/><path fill="none" stroke="#ecc48c" stroke-width="2" d="M27.500 40a4.500 4.500 0 0 0 4 4.500"/>'
# the pain box
folder folder-templates '<path d="M32 23l13 6.500v13.500L32 50l-13-7V29.500z"/><path fill="none" stroke="#ecc48c" stroke-width="1.500" d="M19.500 30L32 36.500 44.500 30M32 36.500V49"/>'

ln -sf folder-download.svg "$theme/places/folder-downloads.svg"
[ ! -d "$HOME/Projects" ] || gio set "$HOME/Projects" metadata::custom-icon-name folder-projects
gsettings set org.gnome.desktop.interface icon-theme My-Dune

# The cursors. The few shapes that are missing here, such as the grabbing hand, come from Adwaita.
mkdir -p "$theme/cursors"
cp "$(dirname "$0")"/cursors/* "$theme/cursors/"
also() {
    shape=$1; shift
    for name in "$@"; do ln -sf "$shape" "$theme/cursors/$name"; done
}
also default left_ptr arrow top_left_arrow
also pointer hand1 hand2
also wait watch
also progress left_ptr_watch half-busy
also text xterm ibeam
also crosshair cross tcross
also not-allowed no-drop forbidden crossed_circle
also move all-scroll fleur size_all
also ew-resize e-resize w-resize col-resize left_side right_side sb_h_double_arrow size_hor
also ns-resize n-resize s-resize row-resize top_side bottom_side sb_v_double_arrow size_ver
also nwse-resize nw-resize se-resize top_left_corner bottom_right_corner bd_double_arrow size_fdiag
also nesw-resize ne-resize sw-resize top_right_corner bottom_left_corner fd_double_arrow size_bdiag
before=$(gsettings get org.gnome.desktop.interface cursor-theme | tr -d "'")
[ "$before" = My-Dune ] || echo "$before" >"$theme/cursor-before"
gsettings set org.gnome.desktop.interface cursor-theme My-Dune
