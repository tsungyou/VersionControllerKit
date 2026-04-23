import Foundation

@MainActor
final class ForceUpdateManager: ObservableObject {
    @Published var shouldShowForceUpdateAlert = false

    private(set) var appStoreURL: URL?
    private var isChecking = false

    func checkForUpdate(
        minimumVersion: String? = nil,
        debugCurrentVersionOverride: String? = nil,
        debugStoreVersionOverride: String? = nil
    ) async {
        guard !isChecking else { return }
        isChecking = true
        defer { isChecking = false }

        guard let bundleID = Bundle.main.bundleIdentifier else { return }
        guard let bundleVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String else { return }
        let currentVersion = debugCurrentVersionOverride ?? bundleVersion
        
        
        // won't execute when published
        if let debugStoreVersionOverride {
            let requiredVersion = minimumVersion ?? debugStoreVersionOverride
            shouldShowForceUpdateAlert = isVersion(currentVersion, olderThan: requiredVersion)
            return
        }

        guard let lookupURL = URL(string: "https://itunes.apple.com/lookup?bundleId=\(bundleID)") else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: lookupURL)
            let response = try JSONDecoder().decode(AppStoreLookupResponse.self, from: data)
            guard let app = response.results.first else { return }

            appStoreURL = URL(string: app.trackViewUrl)
            let requiredVersion = minimumVersion ?? app.version
            shouldShowForceUpdateAlert = isVersion(currentVersion, olderThan: requiredVersion)
        } catch {
            // Keep app usable if network/API fails.
            shouldShowForceUpdateAlert = false
        }
    }

    private func isVersion(_ current: String, olderThan required: String) -> Bool {
        let currentParts = current.split(separator: ".").compactMap { Int($0) }
        let requiredParts = required.split(separator: ".").compactMap { Int($0) }
        let maxCount = max(currentParts.count, requiredParts.count)

        for index in 0..<maxCount {
            let currentValue = index < currentParts.count ? currentParts[index] : 0
            let requiredValue = index < requiredParts.count ? requiredParts[index] : 0

            if currentValue < requiredValue { return true }
            if currentValue > requiredValue { return false }
        }
        return false
    }
}

private struct AppStoreLookupResponse: Decodable {
    let resultCount: Int
    let results: [AppStoreApp]
}

private struct AppStoreApp: Decodable {
    let version: String
    let trackViewUrl: String
}
