import Foundation
import Testing
import AppLocalization

@Test(arguments: Localizer.supportedLanguages)
func everyLanguageProvidesEveryAppString(language: String) throws {
    let localizer = Localizer(preferredLanguages: [language])
    #expect(localizer.language == language)
    let bundle = try #require(Bundle(url: localizer.translationBundleURL))
    #expect(localizer.translationBundleURL.lastPathComponent == "\(language).lproj")
    for key in AppText.allCases {
        let text = bundle.localizedString(forKey: key.rawValue, value: "__MISSING__", table: nil)
        #expect(!text.isEmpty && text != "__MISSING__", "Missing \(key.rawValue) in \(language)")
    }
}

@Test(arguments: [("en-US", "en"), ("ja-JP", "ja"), ("zh-CN", "zh-Hans"), ("zh-SG", "zh-Hans"),
                  ("zh-TW", "zh-Hant"), ("zh-HK", "zh-Hant"), ("ko-KR", "ko"), ("fr-FR", "en")])
func regionPreferencesSelectTheExpectedTranslation(preference: String, expected: String) {
    #expect(Localizer(preferredLanguages: [preference]).language == expected)
}

@Test func respectsPreferenceOrderAndSkipsUnsupportedLanguages() {
    #expect(Localizer(preferredLanguages: ["fr-FR", "ko-KR", "ja-JP"]).language == "ko")
    #expect(Localizer(preferredLanguages: ["en-US", "ja-JP"]).language == "en")
}

@Test(arguments: Localizer.supportedLanguages)
func errorAndDiagnosticFormattingPreservesDetails(language: String) {
    let localizer = Localizer(preferredLanguages: [language])
    for key in [AppText.shortcutHandlerFailure, .shortcutRegistrationFailure] {
        let text = localizer.format(key, Int32(-9878))
        #expect(text.contains("-9878") && !text.contains("%d"))
    }
    let error = localizer.format(.loginFailureDetail, "test-error-detail")
    #expect(error.contains("test-error-detail") && !error.contains("%@"))
    let diagnostic = localizer.format(.diagnosticFrontmost, "com.microsoft.Word")
    #expect(diagnostic.contains("com.microsoft.Word") && !diagnostic.contains("%@"))
}

@Test func chineseScriptsHaveSeparateTranslations() {
    let simplified = Localizer(preferredLanguages: ["zh-CN"]).text(.setupTitle)
    let traditional = Localizer(preferredLanguages: ["zh-TW"]).text(.setupTitle)
    #expect(simplified != traditional)
}

@Test(arguments: Localizer.supportedLanguages)
func permissionGuidanceMatchesTheRunningSystem(language: String) {
    let cases: [(Int, Int, AppText)] = [
        (13, 0, .accessibilityPane), (26, 6, .accessibilityPane),
        (27, 0, .deviceControlPane), (27, 1, .deviceControlPane), (27, 2, .deviceControlPane),
        (27, 3, .protectionOverridePane), (27, 4, .protectionOverridePane), (28, 0, .protectionOverridePane)
    ]
    for (major, minor, pane) in cases {
        let version = OperatingSystemVersion(majorVersion: major, minorVersion: minor, patchVersion: 1)
        let strings = Localizer(preferredLanguages: [language], systemVersion: version)
        let name = strings.text(pane)
        for key in [AppText.permissionRequired, .permissionOpen, .permissionReview, .setupFootnote,
                    .diagnosticPermissionMissing] {
            #expect(strings.text(key).contains(name))
            #expect(!strings.text(key).contains("%@"))
        }
        #expect(strings.text(.setupFootnote).contains("InApp Alt Tab"))
        if pane == .protectionOverridePane {
            #expect(strings.text(.switchingEnabled) == strings.text(.scopedSwitchingEnabled))
            #expect(strings.text(.diagnosticPermissionGranted) == strings.text(.scopedPermissionDetected))
            if language == "ja" {
                #expect(strings.text(.setupFootnote).contains("システムとアプリの保護の上書き"))
                #expect(strings.text(.setupFootnote).contains("アプリを選択"))
            }
        } else {
            #expect(strings.text(.diagnosticPermissionGranted).contains(name))
            #expect(strings.text(.switchingEnabled) != strings.text(.scopedSwitchingEnabled))
            #expect(!strings.text(.setupFootnote).contains("アプリを選択"))
        }
    }
}
