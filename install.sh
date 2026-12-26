#!/bin/sh
# Installs the latest grew release to ~/.local/bin. Set GREW_BIN to use another folder.
set -eu

main() {
    repo=https://github.com/lancekrogers/grew
    base=${GREW_BASE_URL:-$repo/releases/latest/download}
    bin=${GREW_BIN:-$HOME/.local/bin}
    os=$(uname -s)
    cpu=$(uname -m)
    # A shell running under Rosetta reports x86_64 on Apple Silicon.
    if [ "$os" = Darwin ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ]; then cpu=arm64; fi
    case "$os $cpu" in
        "Darwin arm64")
            [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 15 ] || die "grew needs macOS 15 or newer"
            name=grew-macos-arm64 ;;
        "Linux x86_64") name=grew-linux-x86_64 ;;
        "Linux aarch64" | "Linux arm64") name=grew-linux-arm64 ;;
        *) die "there is no grew download for $os on $cpu" ;;
    esac

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    echo "Downloading $name..."
    fetch "$base/$name.tar.gz" "$tmp/$name.tar.gz"
    fetch "$base/checksums.txt" "$tmp/checksums.txt"
    want=$(awk -v f="$name.tar.gz" '$2 == f { print $1 }' "$tmp/checksums.txt")
    if command -v sha256sum >/dev/null; then got=$(sha256sum "$tmp/$name.tar.gz"); else got=$(shasum -a 256 "$tmp/$name.tar.gz"); fi
    if [ -z "$want" ] || [ "$want" != "${got%% *}" ]; then die "the download is damaged; nothing was installed"; fi

    tar -xzf "$tmp/$name.tar.gz" -C "$tmp"
    mkdir -p "$bin"
    # Moved into place, so a copy that is running is not overwritten.
    cp "$tmp/$name/grew" "$bin/.grew.new"
    chmod 755 "$bin/.grew.new"
    mv -f "$bin/.grew.new" "$bin/grew"

    echo "Installed $("$bin/grew" --version) to $bin/grew"
    case ":$PATH:" in
        *":$bin:"*) echo "Run: grew" ;;
        *)
            echo
            echo "$bin is not on your PATH. Add this line to your shell's startup file (such as ~/.zshrc or ~/.bashrc), then open a new terminal:"
            echo "  export PATH=\"$bin:\$PATH\"" ;;
    esac
    echo "To remove it later: grew --uninstall"
}

fetch() {
    if command -v curl >/dev/null; then curl -fsSL -o "$2" "$1" || die "could not download $1"
    elif command -v wget >/dev/null; then wget -qO "$2" "$1" || die "could not download $1"
    else die "install curl or wget first"; fi
}

die() { echo "grew installer: $*" >&2; exit 1; }

main
