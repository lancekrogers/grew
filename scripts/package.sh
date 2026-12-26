#!/bin/sh
# Builds a release archive: package.sh NAME [TARGET]
set -eu
name=$1
target=${2:-}
blood="$HOME/.blood/bin/blood"
"$blood" pkg fetch
mkdir -p "dist/$name"
if [ -n "$target" ]; then
    "$blood" build grew.main --release --target "$target" -o "dist/$name/grew"
else
    "$blood" build grew.main --release -o "dist/$name/grew"
fi
cp -R LICENSE README.md licenses "dist/$name/"
tar -czf "dist/$name.tar.gz" -C dist "$name"
