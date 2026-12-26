#!/bin/sh
# Runs a grew binary the way a new user would, in a throwaway home folder.
# shellcheck disable=SC2088 # The tildes are text grew prints.
set -eu
src=$1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home"
unset GREW_DB
# Moved from their defaults, as some people have them.
export ZDOTDIR="$HOME/zsh" XDG_CONFIG_HOME="$HOME/conf"
mkdir -p "$ZDOTDIR" "$XDG_CONFIG_HOME/fish"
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

# Daily runs: ten terminals open at once, one of them measures, and turning it off undoes it all.
for sh in ${GREW_SHELLS:-bash}; do
    path=$(command -v "$sh")
    case "$sh $(uname -s)" in
        zsh*) rc="$ZDOTDIR/.zshrc" ;;
        "bash Darwin") rc="$HOME/.bash_profile" ;;
        bash*) rc="$HOME/.bashrc" ;;
        fish*) rc="$XDG_CONFIG_HOME/fish/config.fish" ;;
    esac
    { echo "export PATH=\"$HOME/bin:/usr/bin:/bin\""; echo "# mine"; } >"$rc"
    cp "$rc" "$tmp/rc.before"
    mkdir "$HOME/daily-$sh"
    expect "Daily runs are on" env SHELL="$path" "$grew" --daily on "$HOME/daily-$sh"
    expect "Daily runs are on" env SHELL="$path" "$grew" --daily on "$HOME/daily-$sh"
    [ "$(grep -c 'added by grew' "$rc")" = 1 ]
    for _ in 1 2 3 4 5 6 7 8 9 10; do
        case "$sh $(uname -s)" in
            "bash Darwin") "$path" -lc true ;;
            *) "$path" -ic true ;;
        esac </dev/null >"$tmp/shell.out" 2>&1 &
    done
    wait
    n=0
    while ! "$grew" --list | grep -q "daily-$sh  (daily)"; do
        n=$((n + 1))
        if [ "$n" -gt 50 ]; then echo "the daily run did not happen in $sh" >&2; exit 1; fi
        sleep 0.2
    done
    sleep 1
    [ "$("$grew" --list | grep -c "daily-$sh  (daily)")" = 1 ]
    expect "Daily runs are off" "$grew" --daily off
    cmp "$rc" "$tmp/rc.before"
    echo "ok: daily runs in $sh"
done
expect "Daily runs are on" env SHELL="$(command -v bash)" "$grew" --daily on

expect "nothing was deleted" "$grew" --uninstall </dev/null
test -e "$grew"
expect "grew is uninstalled." "$grew" --uninstall --yes
if [ -e "$grew" ] || [ -e "$HOME/.local/share/grew" ]; then echo "uninstall left files behind" >&2; exit 1; fi
if grep -rq "added by grew" "$HOME"; then echo "uninstall left its startup line behind" >&2; exit 1; fi
echo "ok: nothing left behind"
