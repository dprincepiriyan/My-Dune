#!/bin/sh
# The real login script with stand-ins for systemctl and niri: whatever it changes is undone, also after a crash.
root=$(dirname "$(readlink -f "$0")")/..
t=$(mktemp -d) || exit 1
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/bin" "$t/session" "$t/gtk" "$t/apps/zen" && cp "$root/session/my-dune-session" "$t/session/"
export T="$t" XDG_RUNTIME_DIR="$t" PATH="$t/bin:$PATH"
failed=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else
    echo "FAIL $1: expected '$2', got '$3'"
    failed=1
fi; }
fake() {
    printf '#!/bin/sh\n%s\n' "$2" >"$t/bin/$1"
    chmod +x "$t/bin/$1"
}
# Files stand for what systemd remembers. No call here may reach the host's systemctl.
fake systemctl "$(cat <<'MOCK'
echo "$*" >>"$T/calls"
case "$*" in
    *is-active*) test -e "$T/active" ;;
    *is-enabled*) if [ -e "$T/masked" ]; then echo masked-runtime; exit 1; else echo enabled; fi ;;
    *unmask*) rm "$T/masked" ;;
    *mask*) touch "$T/masked" ;;
    *unset-environment*) rm -f "$T/environment" ;;
    *show-environment*) cat "$T/environment" 2>/dev/null ;;
esac
MOCK
)"
# Both record what is changed while the desktop runs, colour the apps, and end with the code they are told to.
desktop='[ -e "$T/masked" ] && [ -e "$T/systemd/user/hype-auto-power-profile.service.d/my-dune.conf" ] && echo changed >"$T/during"
echo colours | tee "$T/gtk/live.css" >"$T/apps/zen/live.css"
exit "$(cat "$T/code")"'
fake niri-session "echo MY_DUNE_ROOT=x >\"\$T/environment\"
$desktop"
fake dbus-run-session "$desktop"
state() {
    [ ! -e "$t/masked" ] || echo masked
    [ ! -e "$t/environment" ] || echo environment
    [ ! -e "$t/systemd/user/hype-auto-power-profile.service.d/my-dune.conf" ] || echo condition
    cat "$t/gtk/live.css" "$t/apps/zen/live.css"
}

for code in 0 1 139; do
    echo $code >"$t/code"
    rm -f "$t/during"
    "$t/session/my-dune-session"
    check "the old setup rests while the desktop runs, exit $code" changed "$(cat "$t/during")"
    check "everything is undone after exit $code" "" "$(state)"
    check "systemd reads the undone files, exit $code" "--user daemon-reload" "$(tail -n 1 "$t/calls")"
done

touch "$t/masked"
"$t/session/my-dune-session"
check "a mask that was there before stays" masked "$(state)"
rm "$t/masked"

: >"$t/calls"
touch "$t/active"
"$t/session/my-dune-session" 2>/dev/null
check "a second login changes nothing" "--user -q is-active niri.service" "$(cat "$t/calls")"
rm "$t/active"

"$t/session/my-dune-session" --preview
check "a preview takes its colours with it" "" "$(state)"
echo MY_DUNE_ROOT=x >"$t/environment"
"$t/session/my-dune-session" --preview
check "a preview leaves a real session's colours" "environment colours colours" "$(state | xargs)"
exit $failed
