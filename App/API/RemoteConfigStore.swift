import SwiftUI
import Foundation
import Supabase
import YahpazDomain

/// Texts, colors and feature flags from the Supabase `app_config` table.
///
/// Applied once per cold start, never mid-session: `load()` runs while the launch spinner
/// is up, and a fetch on foreground only refreshes the cache for the next launch. Swapping
/// colors or labels under an open form would be jarring and could reset view state.
///
/// Nothing here downloads code. Every value is data that a built-in screen reads, which is
/// what App Store guideline 2.5.2 allows.
enum RemoteConfig {
    private static let cacheKey = "remoteConfig.rows.v1"
    private static let lock = NSLock()
    private static var snapshot = RemoteConfigSnapshot.empty

    static var current: RemoteConfigSnapshot {
        lock.lock()
        defer { lock.unlock() }
        return snapshot
    }

    /// Cached rows first, then a fresh fetch capped at `timeout` seconds. Call before the
    /// first real screen renders.
    static func load(timeout: Double = 2) async {
        apply(cachedRows())
        if let fresh = await fetchRows(timeout: timeout) {
            apply(fresh)
            cache(fresh)
        }
    }

    /// Refreshes the cache only; the new values take effect at the next launch.
    static func refreshCache() async {
        if let fresh = await fetchRows(timeout: 5) {
            cache(fresh)
        }
    }

    private static func apply(_ rows: [RemoteConfigRow]) {
        let next = RemoteConfigSnapshot(rows: rows)
        lock.lock()
        snapshot = next
        lock.unlock()
    }

    private static func fetchRows(timeout: Double) async -> [RemoteConfigRow]? {
        #if DEBUG
        if StoreScreenshots.isOn { return nil }
        #endif
        let request = Task { () -> [RemoteConfigRow]? in
            try? await YahpazAPI.shared.client
                .from("app_config")
                .select("kind,key,value")
                .in("platform", values: ["all", "ios"])
                .execute()
                .value
        }
        let timer = Task {
            try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
            request.cancel()
        }
        defer { timer.cancel() }
        return await request.value
    }

    private static func cachedRows() -> [RemoteConfigRow] {
        guard let data = UserDefaults.standard.data(forKey: cacheKey),
              let rows = try? JSONDecoder().decode([RemoteConfigRow].self, from: data)
        else { return [] }
        return rows
    }

    private static func cache(_ rows: [RemoteConfigRow]) {
        if let data = try? JSONEncoder().encode(rows) {
            UserDefaults.standard.set(data, forKey: cacheKey)
        }
    }
}

/// Remote replacement for a Hebrew string, keyed by the string as written in code.
func remoteText(_ original: String) -> String {
    RemoteConfig.current.text(original)
}

/// Feature flag; on unless a row switches it off.
func remoteFlag(_ key: String) -> Bool {
    RemoteConfig.current.isOn(key)
}

/// Routes every `Text("...")` and `Text(someString)` in the app through `remoteText`.
/// A non-generic `String` init beats SwiftUI's `LocalizedStringKey` one for plain
/// literals, so screens need no change. Interpolations that only `LocalizedStringKey`
/// accepts (formatters, dates) still resolve to SwiftUI's init and are not overridable;
/// the app ships no string tables, so nothing is lost by skipping localization here.
extension Text {
    init(_ content: String) {
        self.init(verbatim: remoteText(content))
    }
}

extension Button where Label == Text {
    init(_ title: String, action: @escaping () -> Void) {
        self.init(action: action) { Text(title) }
    }

    init(_ title: String, role: ButtonRole?, action: @escaping () -> Void) {
        self.init(role: role, action: action) { Text(title) }
    }
}
