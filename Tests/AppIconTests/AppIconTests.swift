import AppKit
import Testing
@testable import InAppAltTab

// Never customize the running app or the user's installed copy.
@MainActor
private func withIcons(_ check: (AppIcons, URL, UserDefaults) throws -> Void) throws {
    let id = "InAppAltTabTests." + UUID().uuidString
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(id + ".app")
    let resources = folder.appendingPathComponent("Contents/Resources/IconColors")
    let preferences = try #require(UserDefaults(suiteName: id))
    defer {
        try? FileManager.default.removeItem(at: folder)
        preferences.removePersistentDomain(forName: id)
    }
    try FileManager.default.createDirectory(at: resources, withIntermediateDirectories: true)
    let plist = try PropertyListSerialization.data(fromPropertyList: ["CFBundleIdentifier": id],
                                                    format: .xml, options: 0)
    try plist.write(to: folder.appendingPathComponent("Contents/Info.plist"))
    let bundle = try #require(Bundle(url: folder))
    try check(AppIcons(bundle: bundle, defaults: preferences), folder, preferences)
}

@Test @MainActor func defaultColorAndMissingAssets() throws {
    try withIcons { icons, _, _ in
        #expect(icons.selection == .coral)
        #expect(IconColor.allCases.count == 7)
        #expect(Set(IconColor.allCases.map(\.title)).count == 7)
        #expect(throws: AppIcons.Failure.unavailable) { try icons.select(.mint) }
        #expect(icons.selection == .coral)
    }
}

@Test @MainActor func leavesExternalFinderIconsAlone() throws {
    try withIcons { icons, folder, _ in
        let marker = folder.appendingPathComponent("Icon\r")
        try Data().write(to: marker)
        #expect(icons.selection == nil)
        #expect(throws: AppIcons.Failure.existingIcon) { try icons.select(.coral) }
        #expect(FileManager.default.fileExists(atPath: marker.path))
    }
}

@Test @MainActor func finderChoiceSurvivesReopenAndCanBeCleared() throws {
    try withIcons { icons, folder, preferences in
        let source = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Resources/Icon/SwitchTemplate.png")
        let colors = folder.appendingPathComponent("Contents/Resources/IconColors")
        for color in IconColor.allCases {
            try FileManager.default.copyItem(at: source, to: colors.appendingPathComponent(color.rawValue + ".png"))
        }
        let bundle = try #require(Bundle(url: folder))
        for color in IconColor.allCases.dropFirst() + [.coral] {
            try icons.select(color)
            #expect(AppIcons(bundle: bundle, defaults: preferences).selection == color)
        }
        #expect(!FileManager.default.fileExists(atPath: folder.appendingPathComponent("Icon\r").path))
    }
}
