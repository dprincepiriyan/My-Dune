#!/bin/sh
# Terminal pictures: all shown once per round, never the same one twice in a row.
set -e
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/terminal" "$t/art/local" "$t/bin"
cp "$(dirname "$0")/../terminal/greet.sh" "$t/terminal/"
touch "$t/art/a b.png" "$t/art/c.png" "$t/art/local/d.png"
printf '#!/bin/sh\necho "$4" >>"%s/shown"\n' "$t" >"$t/bin/fastfetch"
printf '#!/bin/sh\necho 80\n' >"$t/bin/tput"
chmod +x "$t/bin/"*
greet() { PATH="$t/bin:$PATH" XDG_STATE_HOME="$t/state" SHELL=/bin/true sh "$t/terminal/greet.sh"; }

for _ in 1 2 3 4 5 6 7 8 9 10 11 12; do greet; done
[ "$(wc -l <"$t/shown")" = 12 ]
[ "$(uniq "$t/shown" | wc -l)" = 12 ] || { echo "same picture twice in a row"; exit 1; }
[ "$(head -n 3 "$t/shown" | sort -u | wc -l)" = 3 ] || { echo "repeat before all were shown"; exit 1; }

# With a single picture it still greets.
rm "$t/art/c.png" "$t/art/local/d.png"; : >"$t/shown"
greet; greet
[ "$(grep -c 'a b.png' "$t/shown")" = 2 ] || { echo "single picture missing"; exit 1; }
echo ok
