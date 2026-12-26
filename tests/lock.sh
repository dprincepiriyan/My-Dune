#!/bin/sh
# The real lock.sh and autolock, with stand-ins for everything that would lock or sleep. Takes a few seconds.
t=$(mktemp -d) || exit 1
trap 'touch "$t/quit"; sleep 0.5; rm -rf "$t"' EXIT
root=$(dirname "$(readlink -f "$0")")/..
mkdir "$t/bin" "$t/lock" && cp -r "$root/session" "$t/" && cp "$root/lock/lock.sh" "$t/lock/"
export T="$t" XDG_RUNTIME_DIR="$t" XDG_STATE_HOME="$t" PATH="$t/bin:$PATH"
failed=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected '$2', got '$3'"; failed=1; fi; }
fake() { printf '#!/bin/sh\n%s\n' "$2" >"$t/bin/$1"; chmod +x "$t/bin/$1"; }

# lock.sh: only exit code 10 means "unlocked"; anything else must bring up hyprlock.
fake hyprlock 'echo hyprlock'
for code in 10 0 1 139; do
    fake qs "exit $code"
    [ $code = 10 ] && want="" || want=hyprlock
    check "scene exits $code" "$want" "$(sh "$t/lock/lock.sh")"
done
rm "$t/my-dune-lock" # a stand-in's leftover "sleep 1" may still hold it

# autolock: every sleep locks, whatever happened before it.
mkfifo "$t/signal"
fake qs 'echo lock >>"$T/log"; touch "$LOCKED"; sleep 0.3; exit 10'
fake hypridle 'exit 0'
fake niri 'until [ -e "$T/quit" ]; do sleep 0.1; done'
fake systemd-inhibit 'while case $1 in --*) ;; *) false ;; esac; do shift; done; exec "$@"'
fake busctl 'read -r line <"$T/signal"; [ "$line" != broken ] && echo "$line"'
signal() { timeout 5 sh -c 'echo "$1" >"$T/signal"' sh "$1" || echo "nobody listens" >>"$t/log"; sleep 0.8; }
locks() { grep -c lock "$t/log"; }
: >"$t/log"
"$t/session/autolock" &
signal '{"type":"b","data":[true]}';  check "locks before sleep" 1 "$(locks)"
signal '{"type":"b","data":[false]}'; check "waking does not lock" 1 "$(locks)"
signal '{"type":"b","data":[true]}';  check "locks before the next sleep" 2 "$(locks)"
signal '{"type":"b","data":[true]}';  check "locks when a wake-up was missed" 3 "$(locks)"
signal broken
signal '{"type":"b","data":[true]}';  check "still guards after an error" 4 "$(locks)"
exit $failed
