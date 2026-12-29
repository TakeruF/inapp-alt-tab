#!/bin/bash
# Keep unrelated archives (for example the notarization upload) out of the feed.
set -euo pipefail
archive="$1"
out="$(cd "$(dirname "$archive")" && pwd)"
cd "$(dirname "$0")/.."
tools="$(bash scripts/fetch-sparkle.sh)/bin"
account="$(plutil -extract CFBundleIdentifier raw Resources/Info.plist)"
version="$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)"
build="$(plutil -extract CFBundleVersion raw Resources/Info.plist)"
public_key="$(plutil -extract SUPublicEDKey raw Resources/Info.plist)"
if [[ "$("$tools/generate_keys" --account "$account" -p)" != "$public_key" ]]; then
    echo "Sparkle signing key does not match SUPublicEDKey." >&2
    exit 1
fi
work="$(mktemp -d "$out/.feed.XXXXXX")"
trap 'rm -rf "$work"' EXIT
name="InApp-Alt-Tab-$version-universal.zip"
cp "$out/$(basename "$archive")" "$work/$name"
prefix="https://github.com/TakeruF/inapp-alt-tab/releases/download/v$version/"
"$tools/generate_appcast" --account "$account" --maximum-deltas 0 --download-url-prefix "$prefix" "$work"
feed="$work/appcast.xml"
"$tools/sign_update" --account "$account" --verify "$feed"
signature="$(python3 - "$feed" "$prefix$name" "$work/$name" "$version" "$build" "$account" <<'PY'
from pathlib import Path
import sys, xml.etree.ElementTree as ET
feed, url, archive, version, build, bundle = sys.argv[1:]
root = ET.parse(feed)
sparkle = '{http://www.andymatuschak.org/xml-namespaces/sparkle}'
item, = root.findall('./channel/item')
file = item.find('enclosure')
if (file.get('url') != url or int(file.get('length')) != Path(archive).stat().st_size
    or item.findtext(sparkle+'version') != build or item.findtext(sparkle+'shortVersionString') != version
    or root.findtext('./channel/'+sparkle+'bundleIdentifier') != bundle):
    sys.exit('Appcast and release metadata do not match')
print(file.attrib[sparkle+'edSignature'])
PY
)"
"$tools/sign_update" --account "$account" --verify "$work/$name" "$signature"
mv "$feed" "$out/appcast.xml"
