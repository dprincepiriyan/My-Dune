#!/bin/sh
# The real study timer, shortened to 2 seconds, must announce its end exactly once.
root=$(dirname "$(readlink -f "$0")")/..
t=$(mktemp -d) || exit 1
trap 'rm -rf "$t"' EXIT
mkdir "$t/bin" && cp "$root/shell/Theme.qml" "$root/shell/study.js" "$t/"
sed 's/length: 25 \* 60000/length: 2000/' "$root/shell/Study.qml" >"$t/Study.qml"
cat >"$t/shell.qml" <<END
import QtQuick
import Quickshell
ShellRoot {
    Component.onCompleted: Study.toggle()
    Timer { interval: 4500; running: true; onTriggered: Qt.quit() }
}
END
printf '#!/bin/sh\necho end >>"%s/log"\n' "$t" >"$t/bin/notify-send" && chmod +x "$t/bin/notify-send"
: >"$t/log"
PATH="$t/bin:$PATH" XDG_RUNTIME_DIR="$t" XDG_STATE_HOME="$t" QT_QPA_PLATFORM=offscreen timeout 15 dbus-run-session qs -p "$t" >"$t/out" 2>&1
ends=$(wc -l <"$t/log")
logged=$(grep -cE '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]+$' "$t/my-dune/study" 2>/dev/null)
[ "$ends" = 1 ] && [ "$logged" = 1 ] && echo "ok   the study timer ends once and is written down once" && exit 0
echo "FAIL the study timer ended $ends times, written down ${logged:-0} times"; cat "$t/out"; exit 1
