#!/bin/sh
# Fails when a shader was edited but its compiled .qsb, the file the shell really uses, was not rebuilt.
cd "$(dirname "$(readlink -f "$0")")/../shell" || exit 1
new=$(mktemp) && trap 'rm -f "$new"' EXIT
failed=0
for f in *.frag; do
    if ! /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" -o "$new" "$f" || ! cmp -s "$new" "$f.qsb"; then
        echo "FAIL rebuild $f"
        failed=1
    fi
done
exit $failed
