#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=2.11.1
sha256=d1ab0b72bb04127d1bc3c530a65521a69399149c772d18937e4b5a18a73ade98
cache="$PWD/.build/dependencies"
mkdir -p "$cache"
archive="$cache/Sparkle-$version.tar.xz"
destination="$cache/Sparkle-$version"
work="$(mktemp -d "$cache/.sparkle.XXXXXX")"
trap 'rm -rf "$work"' EXIT
if [[ ! -f "$archive" ]]; then
    curl -fsSL --proto '=https' --retry 2 \
        "https://github.com/sparkle-project/Sparkle/releases/download/$version/Sparkle-$version.tar.xz" \
        -o "$work/archive"
    echo "$sha256  $work/archive" | shasum -a 256 -c - >&2
    mv "$work/archive" "$archive"
fi
echo "$sha256  $archive" | shasum -a 256 -c - >&2
if [[ ! -f "$destination/Sparkle.framework/Sparkle" ]]; then
    mkdir "$work/extracted"
    tar -xJf "$archive" -C "$work/extracted" Sparkle.framework bin LICENSE
    mv "$work/extracted" "$destination"
fi
echo "$destination"
