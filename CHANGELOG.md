# Changelog

## 1.3.0 — 2026-12-29

- Add signed Sparkle updates from GitHub Releases. Daily checks are on by default and installation requires confirmation.
- Use the Option-arrow icon in the menu bar and a layered coral app icon with six optional Finder colors.
- Show version-specific permission guidance, including per-app access on macOS 27.3.
- Remove the menu bar hover tooltip.

## 1.2.1 — 2026-10-12

- Include full-screen windows on nonzero WindowServer layers in discovery and cache validation, fixing desktop → full-screen switching for apps that use these layers.

## 1.2.0 — 2026-10-12

- Add a macOS app icon to the application bundle and setup window.
- Activate the selected window's Space when switching to or from a full-screen window, with Accessibility fallback if the optional system APIs are unavailable.
- Discover and cache windows omitted from the current Space's Accessibility list with bounded traversal.

## 1.1.1 — 2026-10-12

- Add Developer ID Application signing with Hardened Runtime and a secure timestamp for release builds.
- Add Apple notarization through an existing Xcode developer account or a notarytool Keychain profile.
- Validate the notarization ticket and Gatekeeper acceptance before creating the universal release ZIP and SHA-256 checksum.
- Preserve ad hoc signing for local source builds.

## 1.1.0 — 2026-10-12

- Add Japanese, English, Chinese (Simplified and Traditional), and Korean throughout the setup window, menu bar, permission guidance, errors, and diagnostics.
- Follow macOS preferred languages and per-app language settings, with English fallback.
- Bundle all translations in both Universal and native builds.
- Allow the setup window to wrap translated text and fit longer messages.
- Add localization coverage for missing strings, regional preferences, Chinese script selection, fallback, and formatted error details.

## 1.0.0 — 2026-10-12

First public release.

- Switch between normal windows of the frontmost app with Option + Tab.
- Use Option + Shift + Tab to switch in the opposite direction.
- Hold Option and press Tab repeatedly to cycle in a stable order.
- Perform no window operation when zero or one eligible window is available.
- Restore minimized windows when selected and suspend switching around modal dialogs and sheets.
- Provide menu bar controls for pause/resume, setup, launch at login, and quitting.
- Use Accessibility permission without window previews, screen capture, or network requests.
- Ship a universal macOS app for Apple Silicon and Intel, with the MIT license included.

The setup window and menu use Japanese text. The app requires macOS 13 or later and is ad hoc signed without notarization. Intel runtime behavior, full-screen/other-Space windows, and physical-key reverse/hold-Option cycling remain unverified. Option + Tab switching between Word windows was confirmed by the user on Apple Silicon.
