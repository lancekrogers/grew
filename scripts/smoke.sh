#!/bin/sh
# Runs a grew binary the way a new user would, in a throwaway home folder.
# shellcheck disable=SC2088 # The tildes are text grew prints.
set -eu
src=$1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home"
unset GREW_DB
mkdir -p "$HOME/bin" "$HOME/work"
cp "$src" "$HOME/bin/grew"
grew="$HOME/bin/grew"
big() { dd if=/dev/urandom of="$1" bs=1048576 count="$2" 2>/dev/null; }
expect() {
    want=$1
    shift
    out=$("$@" 2>&1) || true
    case $out in *"$want"*) echo "ok: $want" ;; *) printf 'expected "%s", got:\n%s\n' "$want" "$out" >&2; exit 1 ;; esac
}
big "$HOME/work/old.bin" 15
expect "Biggest right now" "$grew"
big "$HOME/work/new.bin" 20
rm "$HOME/work/old.bin"
expect "~/work/new.bin  (new)" "$grew"
expect "~/work/old.bin  (deleted)" "$grew" --since 2020-01-01
expect '"total_before":null' "$grew" --json "$HOME/work"
expect "Nothing changed." "$grew" "$HOME/work"
expect "~/work" "$grew" --list
expect "there is no folder called" "$grew" nope
expect "nothing was deleted" "$grew" --uninstall </dev/null
test -e "$grew"
expect "grew is uninstalled." "$grew" --uninstall --yes
if [ -e "$grew" ] || [ -e "$HOME/.local/share/grew" ]; then echo "uninstall left files behind" >&2; exit 1; fi
echo "ok: nothing left behind"
