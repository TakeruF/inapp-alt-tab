#if INAPP_SPARKLE
import AppKit
import AppLocalization
import Sparkle

final class AppUpdates: NSObject, SPUStandardUserDriverDelegate {
    private lazy var controller = SPUStandardUpdaterController(
        startingUpdater: false, updaterDelegate: nil, userDriverDelegate: self)
    private var checkingRelease = false
    private var updateAvailable = false

    func start() {
        // Sparkle reads SUEnableAutomaticChecks only as the default. A user's
        // explicit choice survives relaunches and upgrades.
        controller.startUpdater()
    }

    func addItems(to menu: NSMenu) {
        let title: AppText = checkingRelease ? .checkingUpdates : (updateAvailable ? .updateAvailable : .checkUpdates)
        let check = menu.addItem(withTitle: L10n.text(title), action: #selector(checkNow), keyEquivalent: "")
        check.target = self
        check.isEnabled = !checkingRelease && controller.updater.canCheckForUpdates
        let automatic = menu.addItem(withTitle: L10n.text(.automaticChecks),
                                     action: #selector(toggleAutomaticChecks), keyEquivalent: "")
        automatic.target = self
        automatic.state = controller.updater.automaticallyChecksForUpdates ? .on : .off
    }

    @objc private func toggleAutomaticChecks() {
        controller.updater.automaticallyChecksForUpdates.toggle()
    }

    @objc private func checkNow() {
        guard !checkingRelease, controller.updater.canCheckForUpdates else { return }
        if controller.updater.sessionInProgress {
            controller.checkForUpdates(nil)
            return
        }
        checkingRelease = true
        Task {
            defer { checkingRelease = false }
            // Before the first Sparkle release the latest release has no feed.
            // Never use GitHub metadata to authorize or download an update.
            if let version = await legacyVersion() {
                let alert = NSAlert()
                alert.messageText = L10n.text(.noNewerRelease)
                let installed = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
                alert.informativeText = L10n.format(.releaseVersions, installed, version)
                alert.addButton(withTitle: L10n.text(.ok))
                NSApp.activate(ignoringOtherApps: true)
                alert.runModal()
            } else if controller.updater.canCheckForUpdates {
                controller.checkForUpdates(nil)
            }
        }
    }

    private func legacyVersion() async -> String? {
        guard let url = URL(string: "https://api.github.com/repos/TakeruF/inapp-alt-tab/releases/latest") else { return nil }
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 5)
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let release = try? JSONDecoder().decode(LegacyRelease.self, from: data) else { return nil }
        return release.versionWithoutFeed
    }

    var supportsGentleScheduledUpdateReminders: Bool { true }

    func standardUserDriverShouldHandleShowingScheduledUpdate(_ update: SUAppcastItem,
                                                             andInImmediateFocus immediateFocus: Bool) -> Bool {
        immediateFocus
    }

    func standardUserDriverWillHandleShowingUpdate(_ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem,
                                                  state: SPUUserUpdateState) {
        updateAvailable = !handleShowingUpdate
    }

    func standardUserDriverDidReceiveUserAttention(forUpdate update: SUAppcastItem) {
        updateAvailable = false
    }

    func standardUserDriverWillFinishUpdateSession() {
        updateAvailable = false
    }
}
#endif
