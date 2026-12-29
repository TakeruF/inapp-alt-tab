# InApp Alt Tab icons

Open [AppIcon.icon](AppIcon.icon) in Apple Icon Composer. The SVG foreground combines two windows with an Option key and a forward arrow. Its cutouts expose the native background. The default gradient runs from `#FFA292` to `#FF7769`. The dark variant puts a coral mark on charcoal. The mono layer lets macOS apply the selected material and tint.

Use Xcode 26 or later. Run `bash scripts/build-icon.sh` from the repository root to export seven editable documents to `dist/T-icons/Documents`, plus their default previews and the compiled app icon. Edit the original document and the palette in the script. The exported copies are generated files.

The app build runs the same script in staging. Xcode's asset compiler emits `Assets.car` and `AppIcon.icns` for the `AppIcon` name declared in Info.plist. The six other colors are optional Finder overrides, rendered by Icon Composer before signing. No source documents are required at runtime. The 18-point `SwitchTemplate` menu image has 1× and 2× renditions with a thicker cutout and no title bar dots.

Use a fresh build for strict code-signature checks. Finder adds custom icon metadata outside Contents when a user chooses a non-default color. Normal verification still works, but strict verification rejects this Finder metadata. Return to Coral to remove it before verifying or distributing a copy.

To preview a rendition with the selected Xcode, run the following from the project root.

```sh
"$(xcode-select -p)/../Applications/Icon Composer.app/Contents/Executables/ictool" \
  "$PWD/Resources/Icon/AppIcon.icon" --export-image --platform macOS \
  --rendition ClearLight --width 256 --height 256 --scale 1 --output-file "$PWD/dist/clear.png"
```

Available renditions are Default, Dark, ClearLight, ClearDark, TintedLight and TintedDark.
