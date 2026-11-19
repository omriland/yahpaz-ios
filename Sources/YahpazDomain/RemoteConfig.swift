import Foundation

/// One row of the Supabase `app_config` table (web repo migration
/// `20261119120000_app_config.sql`). `value` is jsonb: a string for text and color rows,
/// a boolean for flag rows.
public struct RemoteConfigRow: Codable, Equatable, Sendable {
    public let kind: String
    public let key: String
    public let value: RemoteConfigValue

    public init(kind: String, key: String, value: RemoteConfigValue) {
        self.kind = kind
        self.key = key
        self.value = value
    }
}

public enum RemoteConfigValue: Codable, Equatable, Sendable {
    case string(String)
    case bool(Bool)
    case other

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let flag = try? container.decode(Bool.self) {
            self = .bool(flag)
        } else if let text = try? container.decode(String.self) {
            self = .string(text)
        } else {
            self = .other
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let text): try container.encode(text)
        case .bool(let flag): try container.encode(flag)
        case .other: try container.encodeNil()
        }
    }
}

/// What the app applies. Rows with an unknown kind or a value of the wrong type are
/// dropped, so a typo in the dashboard falls back to the built-in value instead of
/// breaking a screen.
public struct RemoteConfigSnapshot: Equatable, Sendable {
    /// Original Hebrew string as written in code (the localization key) to its replacement.
    public let texts: [String: String]
    /// Theme token such as `field.accent` to 0xRRGGBB.
    public let colors: [String: UInt32]
    public let flags: [String: Bool]

    public static let empty = RemoteConfigSnapshot(texts: [:], colors: [:], flags: [:])

    public init(texts: [String: String], colors: [String: UInt32], flags: [String: Bool]) {
        self.texts = texts
        self.colors = colors
        self.flags = flags
    }

    public init(rows: [RemoteConfigRow]) {
        var texts: [String: String] = [:]
        var colors: [String: UInt32] = [:]
        var flags: [String: Bool] = [:]
        for row in rows {
            let key = row.key.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !key.isEmpty else { continue }
            switch (row.kind, row.value) {
            case ("text", .string(let text)) where !text.isEmpty:
                texts[key] = text
            case ("color", .string(let hex)):
                if let rgb = parseHexColor(hex) { colors[key] = rgb }
            case ("flag", .bool(let on)):
                flags[key] = on
            default:
                continue
            }
        }
        self.init(texts: texts, colors: colors, flags: flags)
    }

    public func text(_ original: String) -> String {
        texts[original] ?? original
    }

    public func color(_ token: String, default fallback: UInt32) -> UInt32 {
        colors[token] ?? fallback
    }

    /// Every flag defaults to on, so the build App Review sees is the full app and a
    /// missing row never hides anything.
    public func isOn(_ flag: String) -> Bool {
        flags[flag] ?? true
    }
}

/// `#1D4E89`, `1D4E89` or `#1d4e89`. Short forms and alpha are rejected.
public func parseHexColor(_ raw: String) -> UInt32? {
    var hex = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if hex.hasPrefix("#") { hex.removeFirst() }
    guard hex.count == 6, hex.allSatisfy(\.isHexDigit) else { return nil }
    return UInt32(hex, radix: 16)
}

/// Feature-flag key for a mobile nav destination, e.g. `tab.contacts`.
public func navFlagKey(_ view: String) -> String {
    "tab.\(view)"
}

/// Nav entries minus the ones switched off remotely.
public func applyNavFlags(_ entries: [MobileNavEntry], config: RemoteConfigSnapshot) -> [MobileNavEntry] {
    entries.filter { config.isOn(navFlagKey($0.view)) }
}
