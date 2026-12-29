#!/bin/sh
# Run the shell's clipboard and goals readers on a private bus with synthetic data.
set -eu
root=$(dirname "$(readlink -f "$0")")/..
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/bin" "$t/.config/scripts" "$t/.local/share/lockin"
cp "$root/shell/Goals.qml" "$t/"
mkdir -p "$t/.cache"
export XDG_CACHE_HOME="$t/.cache"
cat >"$t/.config/scripts/lockin" <<'MOCK'
#!/bin/sh
echo run >>"$HOME/runs"
date +%s%N >"$HOME/.local/share/lockin/goals.json"
echo '{"text":"Day 1 ▰▱ 337d left"}'
MOCK
cat >"$t/bin/cliphist" <<'MOCK'
#!/bin/sh
sleep 0.1
seq 750 | awk '{print $1 "\titem " $1}'
MOCK
chmod +x "$t/bin/cliphist" "$t/.config/scripts/lockin"

# Offscreen Qt has no layer shell. Expose the same picker signals to the real reader.
sed '/Layershell.namespace:/d' "$root/shell/Clipboard.qml" >"$t/Clipboard.qml"
cat >"$t/Picker.qml" <<'QML'
import QtQuick
Item {
    property bool open: false
    property var items
    property string query: ""
    property string prompt
    signal endReached()
    signal chosen(var entry)
}
QML
cat >"$t/shell.qml" <<'QML'
import QtQuick
import Quickshell

ShellRoot {
    id: root
    property bool checked: false
    Clipboard { id: clip; open: true }
    Component.onCompleted: console.log(Goals.script)
    Timer {
        interval: 50
        repeat: true
        running: true
        property int stage: 0
        onTriggered: {
            if (stage === 0 && clip.items.length === 250) {
                stage++;
                clip.query = "750";
            } else if (stage === 1 && clip.items.length === 750) {
                stage++;
                clip.open = false;
                if (clip.items.length) return Qt.exit(1);
                clip.open = true;
                if (clip.items.length) return Qt.exit(2);
                root.checked = true;
                clip.open = false;
            }
        }
    }
    Timer {
        interval: 2500
        running: true
        onTriggered: Qt.exit(clip.items.length === 0 && Goals.day === "Day 1" && root.checked ? 0 : 3)
    }
}
QML
export HOME="$t" XDG_RUNTIME_DIR="$t" XDG_CONFIG_HOME="$t/.config" XDG_STATE_HOME="$t" PATH="$t/bin:$PATH" QT_QPA_PLATFORM=offscreen
if ! timeout 12 dbus-run-session qs -p "$t" >"$t/log" 2>&1 || [ "$(wc -l <"$t/runs")" != 1 ]; then
    cat "$t/log"
    exit 1
fi
echo "ok   clipboard releases previews, and goals run once even when the script rewrites its file"
