#!/bin/sh
# Prints the Homebrew formula: formula.sh VERSION CHECKSUMS
set -eu
version=$1
sums=$2
sha() { awk -v f="$1.tar.gz" '$2 == f { print $1 }' "$sums"; }
url() { echo "https://github.com/lancekrogers/grew/releases/download/v$version/$1.tar.gz"; }
cat <<EOF
class Grew < Formula
  desc "See what grew on your disk since last time"
  homepage "https://github.com/lancekrogers/grew"
  version "$version"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sequoia
    on_arm do
      url "$(url grew-macos-arm64)"
      sha256 "$(sha grew-macos-arm64)"
    end
  end

  on_linux do
    on_arm do
      url "$(url grew-linux-arm64)"
      sha256 "$(sha grew-linux-arm64)"
    end
    on_intel do
      url "$(url grew-linux-x86_64)"
      sha256 "$(sha grew-linux-x86_64)"
    end
  end

  def install
    bin.install "grew"
    prefix.install "licenses"
  end

  test do
    ENV["GREW_DB"] = testpath/"grew.db"
    assert_match "is using", shell_output("#{bin}/grew #{testpath}")
  end
end
EOF
