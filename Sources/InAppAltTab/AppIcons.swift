import AppKit
import AppLocalization

enum IconColor: String, CaseIterable {
    case coral = "Coral", white = "White", violet = "Violet", yellow = "Yellow"
    case mint = "Mint", sky = "Sky", lime = "Lime"

    var title: String {
        let key: AppText = switch self {
        case .coral: .iconCoral
        case .white: .iconWhite
        case .violet: .iconViolet
        case .yellow: .iconYellow
        case .mint: .iconMint
        case .sky: .iconSky
        case .lime: .iconLime
        }
        return L10n.text(key)
    }

    func image(in bundle: Bundle) -> NSImage? {
        guard let url = bundle.url(forResource: rawValue, withExtension: "png", subdirectory: "IconColors"),
              let artwork = NSImage(contentsOf: url) else { return nil }
        // Icon Composer exports the tile edge to edge. Match the macOS icon grid.
        let canvas = NSSize(width: 1024, height: 1024)
        return NSImage(size: canvas, flipped: false) { rect in
            artwork.draw(in: rect.insetBy(dx: 100, dy: 100))
            return true
        }
    }
}

final class AppIcons {
    enum Failure: Error { case existingIcon, unavailable }

    private let bundle: Bundle
    private let defaults: UserDefaults
    private let preference = "finderIconChoice"

    init(bundle: Bundle = .main, defaults: UserDefaults = .standard) {
        self.bundle = bundle
        self.defaults = defaults
    }

    // Finder stores a custom folder icon in a hidden file. Only replace a
    // customization made by this app, never one the user applied in Finder.
    private var customIconDate: Date? {
        let file = bundle.bundleURL.appendingPathComponent("Icon\r")
        return try? file.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
    }

    var selection: IconColor? {
        guard let date = customIconDate else { return .coral }
        guard let saved = defaults.dictionary(forKey: preference),
              saved["modified"] as? Date == date, let name = saved["color"] as? String else { return nil }
        return IconColor(rawValue: name)
    }

    var currentImage: NSImage {
        if let color = selection, color != .coral, let image = color.image(in: bundle) { return image }
        return NSWorkspace.shared.icon(forFile: bundle.bundlePath)
    }

    func select(_ color: IconColor) throws(Failure) {
        guard let previous = selection else { throw .existingIcon }
        guard previous != color else { return }
        guard bundle.bundleURL.pathExtension == "app",
              let image = color.image(in: bundle) else { throw .unavailable }
        // nil removes the Finder override, exposing the native layered icon.
        let override = color == .coral ? nil : image
        guard NSWorkspace.shared.setIcon(override, forFile: bundle.bundlePath) else { throw .unavailable }
        if color == .coral {
            defaults.removeObject(forKey: preference)
        } else if let date = customIconDate {
            defaults.set(["modified": date, "color": color.rawValue], forKey: preference)
        } else {
            throw .unavailable
        }
        if bundle == .main { NSApp.applicationIconImage = override }
    }
}
