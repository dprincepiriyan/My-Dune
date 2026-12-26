#!/bin/sh
# Locks the screen and returns once it is unlocked. The sandworm and the pain box take turns.
# If they fail in any way, hyprlock takes over. To always use hyprlock: touch lock/use-plain
here="$(dirname "$(readlink -f "$0")")"
export LOCKED="$XDG_RUNTIME_DIR/my-dune-locked" # exists while the screen is really locked

exec 9>"$XDG_RUNTIME_DIR/my-dune-lock"
flock -n 9 || exit 0
trap 'rm -f "$LOCKED"' EXIT

if [ ! -e "$here/use-plain" ]; then
    turn="${XDG_STATE_HOME:-$HOME/.local/state}/my-dune-lock"
    SCENE=worm
    [ "$(cat "$turn" 2>/dev/null)" = worm ] && SCENE=box
    mkdir -p "$(dirname "$turn")" && echo "$SCENE" >"$turn"
    # Without its crash handler Quickshell simply ends when it crashes, so hyprlock can start.
    SCENE=$SCENE QS_DISABLE_CRASH_HANDLER=1 qs -p "$here/../shell/lock.qml"
    [ $? = 10 ] && exit 0
fi

{ sleep 1; touch "$LOCKED"; } &
hyprlock -c "$here/hyprlock.conf"
kill $! 2>/dev/null
