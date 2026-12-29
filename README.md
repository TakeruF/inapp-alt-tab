# InApp Alt Tab

A small macOS menu bar app that switches between windows of the **currently focused application** with Option (Alt) + Tab.

For example, if you have multiple Word documents open in separate windows, you can move between them without switching to another application. Switching is immediate, with no preview or window picker. With zero or one eligible window, the shortcut does nothing.

## Requirements

- macOS 13 or later.
- Permission to control the apps whose windows you want to switch.
- Xcode 26 or later with Swift 6.2 and Icon Composer to build the app bundle. The standalone Command Line Tools can still run the Swift tests.

The packaged app uses [Sparkle](https://sparkle-project.org/) for in-app updates. The build script fetches its pinned binary distribution and checks its SHA-256. GitHub releases provide a universal app for Apple Silicon and Intel Macs. Runtime behavior has been tested on Apple Silicon. Intel execution has not been verified. The default source build targets the architecture of the Mac running the build.

## Download and install

Download the universal ZIP from the [latest GitHub release](https://github.com/TakeruF/inapp-alt-tab/releases/latest), extract it, and move **InApp Alt Tab.app** to your Applications folder.

1. Launch **InApp Alt Tab.app**.
2. Click the permission button in the setup window. You can also open **System Settings → Privacy & Security** and choose the pane for your macOS version below.
3. Select **InApp Alt Tab**. If it is missing, use **+** to add it. On macOS 27.3 or later, if prompted, click **Choose Apps** and allow only the apps whose windows you want to switch.
4. Open two windows in an allowed app and press **Option + Tab**.

| macOS | Privacy & Security pane |
| --- | --- |
| 27.3 and later | System & App Protection Override |
| 27.0 through 27.2.x | Device Control and Data Access |
| 13 through 26.x | Accessibility |

You do not need Full Disk Access. [Apple's guide to choosing specific apps](https://support.apple.com/en-us/149699) explains how to review or change the allowed apps. [Existing permissions carry over](https://developer.apple.com/news/?id=oqng0zjk) when upgrading macOS to 27.3.

Starting with 1.1.1, release builds use Developer ID Application signing and Apple notarization. macOS may ask you to confirm the first launch. Window control still requires your permission.

Older releases and default local source builds are ad hoc signed without notarization. macOS may require approval for those copies under **System Settings → Privacy & Security**. When upgrading from an ad hoc build, you may need to remove the old permission entry and grant permission to the signed copy.

To verify the download, put the ZIP and `SHA256SUMS.txt` in the same folder. For version 1.3.0 and later, include `appcast.xml` from the same release. Run the following command in that folder.

```sh
shasum -a 256 -c SHA256SUMS.txt
```

## In-app updates

Starting with version 1.3.0, packaged builds check GitHub Releases daily. Choose **Check for Updates…** in the menu bar for a manual check. Uncheck **Automatically Check for Updates** to turn off scheduled checks. Installation requires confirmation. Versions through 1.2.1 need a manual upgrade.

## Build from source

```sh
git clone https://github.com/TakeruF/inapp-alt-tab.git
cd inapp-alt-tab
swift test
bash scripts/build-app.sh
```

The app is created at `dist/InApp Alt Tab.app`. Follow the installation and permission steps above.

Launch the packaged app with the following command.

```sh
open "dist/InApp Alt Tab.app"
```

Closing the setup window leaves the app running in the menu bar. For development without the packaged icons or updater, run `swift run InAppAltTab`.

Source builds use a local ad hoc signature by default. To choose a different output directory, pass its path to the build script:

```sh
bash scripts/build-app.sh /path/to/output
```

To build the universal app used for releases:

```sh
bash scripts/build-app.sh --universal
```

## Signed and notarized releases

Sparkle signs both the update archive and the appcast. Use the signing key stored under the Keychain account `dev.takeruf.inapp-alt-tab` matching `SUPublicEDKey`. The release script verifies both signatures. Keep a secure backup of the key. Never commit it.

Publish `appcast.xml`, the exact notarized ZIP, and `SHA256SUMS.txt` together on the latest stable GitHub release tagged `v<version>`. Attach all three to a draft before publishing. The client reads `releases/latest/download/appcast.xml`. The feed points to the versioned ZIP and relies on an increasing numeric `CFBundleVersion`.

Release signing requires a **Developer ID Application** certificate and its private key in your local Keychain. List usable identities with `security find-identity -v -p codesigning`.

```sh
export DEVELOPER_ID_APPLICATION='Developer ID Application: Your Name (TEAMID)'
bash scripts/release.sh prepare
bash scripts/release.sh finish
```

`prepare` runs the tests, builds both architectures, enables Hardened Runtime, signs with a secure timestamp, and submits to Apple using the developer account already configured in Xcode. `finish` exports the notarized app, validates its attached ticket and Gatekeeper acceptance, and creates `dist/<version>/InApp-Alt-Tab-<version>-universal.zip`, `appcast.xml`, and `SHA256SUMS.txt`. If Apple is still processing, rerun `finish` later. Keep the submitted archive until completion; `prepare` refuses to overwrite it.

For `notarytool` instead of Xcode account authentication, securely save credentials with `xcrun notarytool store-credentials`, then set `NOTARY_KEYCHAIN_PROFILE` to that profile's name for both commands. Passwords and API keys must stay out of the repository and command history. The notarytool path retains Apple's submission status and log in the release directory.

To build a signed app without submitting it for notarization:

```sh
bash scripts/build-app.sh --universal --sign "$DEVELOPER_ID_APPLICATION" dist/signed
```

Signing alone does not notarize the app. Publish the ZIP produced by `finish`, which packages the app after its notarization ticket is attached. The release does not enable App Sandbox because window switching uses the Accessibility API.

## App language

The setup window, menu bar, permission guidance, errors, and diagnostic messages support:

- English
- Japanese
- Chinese (Simplified and Traditional)
- Korean

The app follows the preferred language order in macOS, including per-app language settings. If no supported language matches, it uses English. To choose a language just for this app, add **InApp Alt Tab** under **System Settings → General → Language & Region → Applications**, choose the language, and restart the app. This does not change the language of other applications.

Translation resources are included in the app bundle, so downloaded copies work without the source repository.

## Shortcuts

| Shortcut | Action |
| --- | --- |
| Option + Tab | Switch immediately to the next window of the focused app |
| Option + Shift + Tab | Switch in the opposite direction |
| Hold Option and press Tab repeatedly | Cycle through the app's windows |

The window order stays stable while Option is held, even if raising a window changes the order returned by macOS. Releasing Option ends that cycle. A new cycle starts from the focused window.

## Behavior

- Only the frontmost application's normal windows are eligible.
- Zero or one eligible window produces no window operation.
- Minimized windows are included and restored when selected.
- Full-screen windows and windows on other Spaces are included. Selecting one moves to its Space without leaving full-screen mode.
- Switching is suspended while the focused window has a modal dialog or an attached sheet.
- Command + Tab continues to work as usual.
- The menu bar provides pause/resume, help and settings, launch at login, and quit controls.
- Launch at login is off by default. Install the app in your Applications folder before enabling it.

## App icon

Open **Help & Settings** from the menu bar and select one of the seven icons. The menu bar keeps the same monochrome Option-arrow symbol on light and dark backgrounds.

**Coral (Default)** uses the layered Icon Composer icon. On macOS 26 and later, choose Default, Dark, Clear, or Tinted under **System Settings → Appearance**. Older systems use the bundled fallback.

The other six colors use Finder custom icons on the current copy of the app. They require a writable copy and use a fixed image. Selecting Coral again removes the override and restores system styling. Replacing the app during an update can reset the custom color. The app leaves an existing custom icon from Finder alone.

## Compatibility and limitations

Applications must expose their windows through the macOS Accessibility API. In-app tabs are not separate windows. Tool palettes and dialog windows are excluded.

Cross-Space activation and discovery use optional, dynamically resolved macOS system APIs because public Accessibility raising alone does not enter a full-screen Space. Future macOS changes may disable that functionality; ordinary Accessibility switching remains available. Applications that do not expose usable Accessibility window elements may still be unsupported.

Discovery of windows omitted from an application's current-Space Accessibility list is bounded to approximately 120 ms per shortcut, with a maximum of 4,096 element attempts and a short per-element IPC timeout. Found windows are cached and checked against current WindowServer window IDs. Apps with sparse Accessibility IDs may require another shortcut invocation before every window is discovered.

## Privacy and permissions

The app uses the Accessibility API to enumerate and focus windows. It registers only its two shortcuts and observes modifier changes to detect Option-key releases. It does not collect or save typed text or document contents.

Window switching runs locally without screenshots or Screen Recording permission. Update checks contact GitHub for release metadata and a signed appcast. Sparkle system profiling is disabled. Local preferences store update settings, pause state, whether setup has been shown, and the selected custom icon color and its modification date. Operational errors may be recorded in the macOS system log without window titles or document contents.

WindowServer metadata is used only to match window IDs and process IDs for cross-Space discovery. All stacking layers are included because full-screen windows can use nonzero layers; Accessibility roles and subroles determine which windows are eligible. Window images are not captured; window titles are not used or stored.

## Troubleshooting

**Option + Tab is unavailable:** Quit or reconfigure any other app that uses the same shortcut, such as AltTab. Then restart InApp Alt Tab or toggle its enable menu item off and on. Registration errors appear in the menu and setup window.

**Windows do not switch:** Check the [permission for your macOS version](#download-and-install). On macOS 27.3 or later, check that the specific app you are using is allowed. A positive `--check-permission` result does not verify access to every app. Confirm that the frontmost app has at least two normal windows. Close any modal dialog or sheet before trying again.

**Launch at login fails:** Move the app into your Applications folder. Check the relevant approval under **System Settings → General → Login Items** if macOS requests it.

## Development and verification

```sh
swift test
bash scripts/build-app.sh
```

The eight window-cycle tests cover empty/single-window cases, duplicate entries, forward and backward cycling, enumeration changes, delayed focus reports, Option release, application changes, and windows being opened or closed. Five localization tests cover complete translations, regional language matching, preference order, English fallback, Chinese script variants, and formatted error details.

The app has been built and launched on macOS 27.0.1. Shortcut registration has been checked, and the diagnostic command has switched between two blank Word documents in both directions and performed no operation with one document window. The user has also confirmed that pressing Option + Tab on a physical keyboard switches between Word document windows. Reverse switching with physical keys and the full hold-Option workflow still need manual verification.

For 1.1.0, packaged translations, localized permission descriptions, regional selection, and English fallback were checked. Setup windows were visually checked in all five locales on Apple Silicon.

For 1.1.1, all 13 tests pass. The extracted universal release ZIP was checked for Developer ID signing, Hardened Runtime, and secure timestamps in both architectures, a valid attached notarization ticket, and Gatekeeper acceptance as `Notarized Developer ID`. The signed app launches on Apple Silicon with switching enabled, and both shortcuts register successfully. Intel runtime behavior and physical-key reverse/hold-Option cycling remain unverified.

For 1.2.0, all 13 tests pass. The extracted universal release ZIP was checked for Developer ID signing, a valid attached notarization ticket, Gatekeeper acceptance as `Notarized Developer ID`, the bundled app icon, and its SHA-256 checksum. On macOS 27.0.1 / Apple Silicon, a separate AppKit test app with two temporary blank windows verified full-screen → desktop, desktop → full-screen, and full-screen → full-screen switching in both directions using the signed diagnostic executable. The target became the key window on the active Space, and full-screen windows stayed full-screen. Each diagnostic invocation started with a fresh switcher, also testing discovery without a prior window cache. Physical-key full-screen reverse/hold-Option cycling and multiple-monitor/Split View behavior remain unverified.

For 1.2.1, a nonzero-layer regression was reproduced using two temporary blank AppKit windows, with the full-screen window on layer 3. The installed 1.2.0 diagnostic could switch from full-screen to desktop but reported no switch on the return. Removing the layer filter restored desktop → full-screen switching, and forward and backward round trips reached the target's active Space and key window while preserving full-screen mode. All 13 tests pass. The user also confirmed switching works after installing the fix. Diagnostic checks and physical-key delivery are separate evidence.

Quit the running app before checking shortcut registration:

```sh
"dist/InApp Alt Tab.app/Contents/MacOS/InAppAltTab" --check-shortcuts
"dist/InApp Alt Tab.app/Contents/MacOS/InAppAltTab" --check-permission
```

To test window operations separately from keyboard delivery, keep the target app in the foreground and invoke the following from a background process:

```sh
"dist/InApp Alt Tab.app/Contents/MacOS/InAppAltTab" --switch-once
"dist/InApp Alt Tab.app/Contents/MacOS/InAppAltTab" --switch-once --backwards
```

Running these commands from a foreground terminal makes the terminal itself the target. The diagnostic prints the frontmost application's bundle identifier and whether a window operation was performed.

To inspect packaged translations without changing saved language settings:

```sh
"dist/InApp Alt Tab.app/Contents/MacOS/InAppAltTab" --dump-localization -AppleLanguages '(ko)'
```

Replace `ko` with `en`, `ja`, `zh-Hans`, or `zh-Hant`. The report includes the selected language, resource bundle path, and translated strings. For a temporary setup preview, launch the app with `--show-setup` and the same language argument after quitting any running copy.

For 1.3.0, all 20 tests passed. On Apple Silicon, an isolated copy of the updater detected a signed test feed and rejected a modified copy. Daily checks started enabled, and a manual change persisted across launches. The extracted universal ZIP passed signature, notarization and Gatekeeper checks. The first public upgrade through Sparkle will require a newer release.

## Implementation

The app uses Swift, AppKit, ApplicationServices, Carbon, and ServiceManagement. Global shortcuts are registered with Carbon. Accessibility windows are enumerated for the frontmost process and raised with `AXRaise`, followed by writable focus attributes. The frontmost process is checked again before acting.

For windows outside the current Space, WindowServer IDs are matched to Accessibility window roots using a bounded remote-element traversal. `_SLPSSetFrontProcessWithOptions` activates the selected window's Space. The optional `_AXUIElementGetWindow`, `_AXUIElementCreateWithRemoteToken`, and WindowServer functions are loaded at runtime rather than linked as launch-time requirements. This technique was checked against [AltTab's Accessibility wrapper](https://github.com/lwouis/alt-tab-macos/blob/master/src/macos/api-wrappers/AXUIElement.swift) and [window activation implementation](https://github.com/lwouis/alt-tab-macos/blob/master/src/switcher/state/Window.swift).

`WindowCycle` contains the window-order logic and its tests. `AppLocalization` contains native localized string resources and language-selection tests. The executable target contains shortcut handling, window operations, setup, and menu bar controls. `scripts/build-app.sh` creates and signs the app bundle and includes the license and all localization resources.

The [Icon Composer source](Resources/Icon/AppIcon.icon) is compiled during packaging. Run `bash scripts/build-icon.sh` to export all seven editable documents. See [icon build notes](Resources/Icon/README.md).

## Acknowledgments

[AltTab](https://github.com/lwouis/alt-tab-macos) was consulted as a reference for global shortcut registration and Accessibility window operations. InApp Alt Tab is an independent implementation.

Packaged builds include [Sparkle](https://github.com/sparkle-project/Sparkle) for in-app updates. Its license is included in `Contents/Resources/Sparkle-LICENSE.txt`.

## License

Copyright (c) 2026 TakeruF. Released under the [MIT License](LICENSE).
