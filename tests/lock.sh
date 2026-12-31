#!/bin/sh
# The real lock.sh and autolock, with stand-ins for everything that would lock or sleep. Takes a few seconds.
t=$(mktemp -d) || exit 1
trap 'touch "$t/quit"; sleep 0.5; rm -rf "$t"' EXIT
root=$(dirname "$(readlink -f "$0")")/..
mkdir "$t/bin" "$t/lock" && cp -R "$root/session" "$t/" && cp "$root/lock/lock.sh" "$t/lock/"
export T="$t" WAYLAND_DISPLAY=wayland-1 XDG_RUNTIME_DIR="$t" XDG_STATE_HOME="$t" PATH="$t/bin:$PATH"
failed=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else
    echo "FAIL $1: expected '$2', got '$3'"
    failed=1
fi; }
fake() {
    printf '#!/bin/sh\n%s\n' "$2" >"$t/bin/$1"
    chmod +x "$t/bin/$1"
}

# lock.sh: only exit code 10 means "unlocked"; anything else must bring up hyprlock.
fake hyprlock "$(cat <<'MOCK'
echo hyprlock >>"$T/fallback"
MOCK
)"
for code in 10 0 1 139; do
    fake qs "exit $code"
    [ $code = 10 ] && want="" || want=hyprlock
    : >"$t/fallback"
    sh "$t/lock/lock.sh"
    check "scene exits $code" "$want" "$(cat "$t/fallback")"
done
# Stand-ins log readiness to a private file. No call here may reach the host's systemctl.
fake systemctl "$(cat <<'MOCK'
test -f "$T/my-dune-locked-wayland-1" && echo "$1" >>"$T/power"
MOCK
)"
fake hyprlock "$(cat <<'MOCK'
sleep 1.3
echo "onLockLocked called"
sleep 0.6
MOCK
)"
fake qs "$(cat <<'MOCK'
exit 1
MOCK
)"
: >"$t/power"
"$t/lock/lock.sh" --suspend &
request=$!
sleep 1.1
check "a running fallback alone is not ready" "" "$(cat "$t/power")"
wait "$request"
check "suspend follows confirmation" suspend "$(cat "$t/power")"
sleep 0.8
check "unlock removes the marker" no "$(if [ -e "$t/my-dune-locked-wayland-1" ]; then echo yes; else echo no; fi)"
fake hyprlock "$(cat <<'MOCK'
exit 1
MOCK
)"
touch "$t/my-dune-locked-wayland-1"
if "$t/lock/lock.sh" --suspend 2>/dev/null; then failed=1; fi
check "a stale marker cannot start suspend" suspend "$(cat "$t/power")"
fake qs "$(cat <<'MOCK'
echo scene >>"$T/count"
sleep 0.3
touch "$LOCKED"
sleep 0.6
exit 10
MOCK
)"
"$t/lock/lock.sh" --ready &
first=$!
"$t/lock/lock.sh" --ready || failed=1
wait "$first" || failed=1
check "concurrent callers share one locker" 1 "$(wc -l <"$t/count")"
sleep 0.8
# A preview window that is locked says nothing about the real screen.
: >"$t/count"
WAYLAND_DISPLAY=wayland-2 "$t/lock/lock.sh" --ready
"$t/lock/lock.sh" --ready || failed=1
check "a locked preview does not stop the real lock" 2 "$(wc -l <"$t/count")"
sleep 0.8

# autolock: every sleep locks, whatever happened before it.
mkfifo "$t/signal"
fake qs "$(cat <<'MOCK'
echo lock >>"$T/log"
touch "$LOCKED"
sleep 0.3
exit 10
MOCK
)"
fake hypridle "$(cat <<'MOCK'
until [ -e "$T/quit" ]; do sleep 0.1; done
MOCK
)"
fake niri "$(cat <<'MOCK'
until [ -e "$T/quit" ]; do sleep 0.1; done
MOCK
)"
fake systemd-inhibit "$(cat <<'MOCK'
while case $1 in --*) ;; *) false ;; esac; do shift; done; exec "$@"
MOCK
)"
fake busctl "$(cat <<'MOCK'
read -r line <"$T/signal"; [ "$line" != broken ] && echo "$line"
MOCK
)"
signal() {
    timeout 5 sh -c 'echo "$1" >"$T/signal"' sh "$1" || echo "nobody listens" >>"$t/log"
    sleep 0.8
}
locks() { grep -c lock "$t/log"; }
: >"$t/log"
"$t/session/autolock" &
signal '{"type":"b","data":[true]}'
check "locks before sleep" 1 "$(locks)"
signal '{"type":"b","data":[false]}'
check "waking does not lock" 1 "$(locks)"
signal '{"type":"b","data":[true]}'
check "locks before the next sleep" 2 "$(locks)"
signal '{"type":"b","data":[true]}'
check "locks when a wake-up was missed" 3 "$(locks)"
signal broken
signal '{"type":"b","data":[true]}'
check "still guards after an error" 4 "$(locks)"
exit $failed
