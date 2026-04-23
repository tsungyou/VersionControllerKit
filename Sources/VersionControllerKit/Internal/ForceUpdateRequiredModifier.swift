import SwiftUI

struct ForceUpdateRequiredModifier: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @StateObject private var forceUpdateManager = ForceUpdateManager()

    let minimumVersion: String?
    let allowCancel: Bool

    func body(content: Content) -> some View {
        content
            .task(id: scenePhase) {
                guard scenePhase == .active else { return }
                await forceUpdateManager.checkForUpdate(
                    minimumVersion: minimumVersion,
                    debugCurrentVersionOverride: launchArgumentValue("-forceUpdateMockCurrentVersion"),
                    debugStoreVersionOverride: launchArgumentValue("-forceUpdateMockStoreVersion")
                )
            }
            .alert("發現新版本", isPresented: $forceUpdateManager.shouldShowForceUpdateAlert) {
                Button("前往更新") {
                    if let url = forceUpdateManager.appStoreURL {
                        openURL(url)
                    } else if let fallbackURL = URL(string: "https://apps.apple.com") {
                        openURL(fallbackURL)
                    }
                }
                if allowCancel {
                    Button("稍後更新", role: .cancel) {}
                }
            } message: {
                Text("為了繼續使用，請先更新到最新版本。")
            }
    }

    private func launchArgumentValue(_ key: String) -> String? {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: key), index + 1 < args.count else { return nil }
        return args[index + 1]
    }
}
