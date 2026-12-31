#!/bin/sh
# Locks the screen and returns once it is unlocked. The sandworm and the pain box take turns.
# If they fail in any way, hyprlock takes over. To always use hyprlock: touch lock/use-plain
here=$(dirname "$(readlink -f "$0")")
: "${XDG_RUNTIME_DIR:?Missing session runtime directory}"
# One of each per session: a locked preview must not pass for a locked screen.
export LOCKED="$XDG_RUNTIME_DIR/my-dune-locked-${WAYLAND_DISPLAY##*/}"

guard="$XDG_RUNTIME_DIR/my-dune-lock-${WAYLAND_DISPLAY##*/}"
ready() {
    [ -e "$LOCKED" ] || return 1
    flock -n -E 42 "$guard" true
    [ "$?" = 42 ] && [ -e "$LOCKED" ]
}

# Sleep callers must wait for the compositor even if the idle timer started the locker.
case "$1" in
    --ready | --suspend)
        if ! ready; then
            "$here/lock.sh" </dev/null >&2 &
            owner=$!
            # A stuck client cannot keep a menu action or sleep inhibitor waiting forever.
            for _ in $(seq 1 120); do
                ready && break
                # A duplicate caller exits early while the first locker holds the guard.
                if ! kill -0 "$owner" 2>/dev/null && flock -n "$guard" true; then break; fi
                sleep 0.1
            done
        fi
        if ! ready; then
            echo "My-Dune: could not confirm the session lock" >&2
            exit 1
        fi
        if [ "$1" = --suspend ]; then exec systemctl suspend; fi
        exit 0
        ;;
esac

exec 9>"$guard"
flock -n -E 42 9 || {
    [ "$?" = 42 ] && exit 0; exit 1
}
rm -f "$LOCKED" || exit 1
trap 'rm -f "$LOCKED"' EXIT

if [ ! -e "$here/use-plain" ]; then
    turn="${XDG_STATE_HOME:-$HOME/.local/state}/my-dune-lock"
    SCENE=worm
    [ "$(cat "$turn" 2>/dev/null)" = worm ] && SCENE=box
    mkdir -p "$(dirname "$turn")" && echo "$SCENE" >"$turn"
    # Without its crash handler Quickshell simply ends when it crashes, so hyprlock can start.
    SCENE=$SCENE QS_DISABLE_CRASH_HANDLER=1 qs -p "$here/../shell/lock.qml" 9>&-
    [ $? = 10 ] && exit 0
fi

rm -f "$LOCKED" || exit 1
# Hyprlock logs the compositor's locked event. Drain the pipe until it exits.
hyprlock --grace 0 --immediate-render --no-fade-in --verbose -c "$here/hyprlock.conf" 9>&- 2>&1 |
    while IFS= read -r line; do
        case "$line" in
            *"onLockLocked called"*) touch "$LOCKED" ;;
        esac
    done
