import Foundation
import YahpazDomain

/// `yahpz.com/ios/version.json` (web repo `op-yh-26/public/ios/version.json`). `minBuild`
/// blocks the app until it is updated; `latestBuild` above the installed build offers a
/// dismissible update. Other keys in that file are ignored.
struct IosVersionManifest: Decodable {
    var minBuild: Int
    var latestBuild: Int?
    var messageHe: String?
    var softMessageHe: String?
    /// App Store page; add it to version.json once the app is live.
    var appStoreUrl: String?
}

struct SoftUpdateOffer: Equatable {
    var latestBuild: Int
    var messageHe: String
    var appStoreUrl: String?
}

struct AppUpdateStatus {
    var force: ForceUpdateRequired?
    var soft: SoftUpdateOffer?
}

let DEFAULT_SOFT_UPDATE_MESSAGE = "יש גרסה חדשה של האפליקציה."

private let softUpdateDismissedKey = "softUpdate.dismissedBuild"

func rememberSoftUpdateDismissed(build: Int) {
    UserDefaults.standard.set(build, forKey: softUpdateDismissedKey)
}

struct ForceUpdateRequired: Equatable {
    var messageHe: String
    var appStoreUrl: String?
}

let DEFAULT_FORCE_UPDATE_MESSAGE =
    "יש גרסה חדשה של האפליקציה. יש להוריד ולהתקין כדי להמשיך."

func installedBuildNumber(
    bundle: Bundle = .main
) -> Int {
    let raw = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0"
    return Int(raw.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
}

func installedVersionName(
    bundle: Bundle = .main
) -> String {
    let raw = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    return raw.trimmingCharacters(in: .whitespacesAndNewlines)
}

/// One fetch of version.json. `force` non-nil: the app shows only the update screen.
/// `soft` non-nil: a newer build is out and the user has not dismissed it.
func checkAppUpdate(currentBuild: Int) async -> AppUpdateStatus {
    #if DEBUG
    if StoreScreenshots.isOn { return AppUpdateStatus() }
    #endif
    guard let manifest = await fetchIosVersionManifest() else { return AppUpdateStatus() }
    let storeUrl = manifest.appStoreUrl?.trimmingCharacters(in: .whitespacesAndNewlines)
    if needsForceUpdate(currentBuild: currentBuild, minBuild: manifest.minBuild) {
        return AppUpdateStatus(force: ForceUpdateRequired(
            messageHe: nonEmpty(manifest.messageHe) ?? DEFAULT_FORCE_UPDATE_MESSAGE,
            appStoreUrl: storeUrl
        ))
    }
    let dismissed = UserDefaults.standard.integer(forKey: softUpdateDismissedKey)
    guard offersSoftUpdate(
        currentBuild: currentBuild,
        latestBuild: manifest.latestBuild,
        minBuild: manifest.minBuild,
        dismissedBuild: dismissed
    ), let latest = manifest.latestBuild else {
        return AppUpdateStatus()
    }
    return AppUpdateStatus(soft: SoftUpdateOffer(
        latestBuild: latest,
        messageHe: nonEmpty(manifest.softMessageHe) ?? DEFAULT_SOFT_UPDATE_MESSAGE,
        appStoreUrl: storeUrl
    ))
}

private func nonEmpty(_ raw: String?) -> String? {
    let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? nil : trimmed
}

private func fetchIosVersionManifest() async -> IosVersionManifest? {
    var request = URLRequest(url: AppConfig.iosVersionUrl)
    request.httpMethod = "GET"
    request.cachePolicy = .reloadIgnoringLocalCacheData
    request.timeoutInterval = 5
    request.setValue("no-store", forHTTPHeaderField: "Cache-Control")
    request.setValue("no-cache", forHTTPHeaderField: "Pragma")
    let config = URLSessionConfiguration.ephemeral
    config.requestCachePolicy = .reloadIgnoringLocalCacheData
    config.urlCache = nil
    config.timeoutIntervalForRequest = 5
    config.timeoutIntervalForResource = 5
    let session = URLSession(configuration: config)
    defer { session.invalidateAndCancel() }
    do {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            return nil
        }
        return try JSONDecoder().decode(IosVersionManifest.self, from: data)
    } catch {
        return nil
    }
}
