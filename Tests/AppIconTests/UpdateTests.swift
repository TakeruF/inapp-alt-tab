import AppLocalization
import Foundation
import Testing
@testable import InAppAltTab

@Test @MainActor func onlyKnownPreSparkleReleasesCanSkipTheFeed() throws {
    func legacy(_ tag: String, asset: String = "archive.zip") throws -> String? {
        let data = try JSONSerialization.data(withJSONObject: ["tag_name": tag, "assets": [["name": asset]]])
        return try JSONDecoder().decode(LegacyRelease.self, from: data).versionWithoutFeed
    }
    #expect(try legacy("v1.2.1") == "1.2.1")
    #expect(try legacy("v1.2.1", asset: "appcast.xml") == nil)
    #expect(try legacy("v1.3.0") == nil)
    #expect(try legacy("v1.3.1") == nil)
}

@Test(arguments: Localizer.supportedLanguages)
func updateMessagesReportBothVersions(language: String) {
    let message = Localizer(preferredLanguages: [language]).format(.releaseVersions, "1.3.0", "1.2.1")
    #expect(message.contains("1.3.0") && message.contains("1.2.1") && !message.contains("%@"))
}

@Test func signedUpdatesAreCheckedDailyWithoutAutomaticInstallation() throws {
    let info = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().appendingPathComponent("Resources/Info.plist")
    let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: info), format: nil)
    let settings = try #require(plist as? [String: Any])
    for key in ["SUEnableAutomaticChecks", "SURequireSignedFeed", "SUVerifyUpdateBeforeExtraction"] {
        #expect(settings[key] as? Bool == true)
    }
    #expect(settings["SUScheduledCheckInterval"] as? Int == 86400)
    #expect(settings["SUAutomaticallyUpdate"] as? Bool == false)
    #expect(settings["SUEnableSystemProfiling"] as? Bool == false)
    let key = try #require(settings["SUPublicEDKey"] as? String)
    #expect(Data(base64Encoded: key)?.count == 32)
}
