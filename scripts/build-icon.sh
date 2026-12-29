#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Standalone builds also leave the seven editable Icon Composer documents in dist.
out="${1:-$PWD/dist/T-icons}"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
documents="${2:-$out/Documents}"
ictool="$(xcode-select -p)/../Applications/Icon Composer.app/Contents/Executables/ictool"
if [[ ! -x "$ictool" ]]; then
    echo "Select Xcode 26 or later with Icon Composer to build the app icons." >&2
    exit 1
fi

# Keep the foreground, geometry and system appearance settings in one source.
python3 - "$documents" <<'PY'
import json, pathlib, shutil, sys

source = pathlib.Path("Resources/Icon/AppIcon.icon")
output = pathlib.Path(sys.argv[1])
def color(hex_string):
    return "extended-srgb:" + ",".join(f"{byte / 255:.5f}" for byte in bytes.fromhex(hex_string)) + ",1.00000"

shutil.copytree(source, output / "Coral.icon", dirs_exist_ok=True)
for name, top, bottom in [
    ("White", "ffffff", "f9f9f9"), ("Violet", "a3a9ff", "7b82ff"),
    ("Yellow", "ffed83", "ffcb26"), ("Mint", "92f8df", "50e7bf"),
    ("Sky", "d1f2ff", "92d8ff"), ("Lime", "e3ffa0", "b8f471"),
]:
    document = output / (name + ".icon")
    shutil.copytree(source, document, dirs_exist_ok=True)
    settings = document / "icon.json"
    icon = json.loads(settings.read_text())
    icon["fill-specializations"][0]["value"]["linear-gradient"] = [color(top), color(bottom)]
    layer = icon["groups"][0]["layers"][0]
    layer["fill-specializations"][1]["value"]["solid"] = color(bottom)
    settings.write_text(json.dumps(icon, indent=2) + "\n")
PY

xcrun actool "$PWD/Resources/Icon/AppIcon.icon" --compile "$out" \
    --app-icon AppIcon --platform macosx --minimum-deployment-target 13.0 \
    --target-device mac --output-partial-info-plist "$work/icons.plist" \
    --output-format human-readable-text --warnings --errors
test -s "$out/Assets.car" && test -s "$out/AppIcon.icns" || exit 1

mkdir -p "$out/IconColors"
for document in "$documents"/*.icon; do
    color="$(basename "$document" .icon)"
    "$ictool" "$document" --export-image --platform macOS --rendition Default \
        --width 824 --height 824 --scale 1 --output-file "$out/IconColors/$color.png" >/dev/null
    test -s "$out/IconColors/$color.png"
done
