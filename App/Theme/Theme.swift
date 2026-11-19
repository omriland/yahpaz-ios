import SwiftUI
import YahpazDomain

/// Each token can be overridden by an `app_config` color row keyed `field.<name>` or
/// `command.<name>` (e.g. `field.accent`). Hairline and strong keep their opacity and
/// follow their base color's row.
enum FieldTheme {
    static var page: Color { remote("field.page", 0xF6F8FA) }
    static var raised: Color { remote("field.raised", 0xFFFFFF) }
    static var sunken: Color { remote("field.sunken", 0xEDF1F5) }
    static var textPrimary: Color { remote("field.textPrimary", 0x0F1B2D) }
    static var textSecondary: Color { remote("field.textSecondary", 0x445A73) }
    static var textMuted: Color { remote("field.textMuted", 0x5B6F86) }
    static var textOnAccent: Color { remote("field.textOnAccent", 0xFFFFFF) }
    static var accent: Color { remote("field.accent", 0x1D4E89) }
    static var accentHover: Color { remote("field.accentHover", 0x17416E) }
    static var accentSubtle: Color { remote("field.accentSubtle", 0xEDF4FB) }
    static var hairline: Color { remote("field.textPrimary", 0x0F1B2D).opacity(0.12) }
    static var strong: Color { remote("field.textPrimary", 0x0F1B2D).opacity(0.55) }
    static var done: Color { remote("field.done", 0x2E7D5B) }
    static var doneTint: Color { remote("field.doneTint", 0xE3F1EA) }
    static var doneOnTint: Color { remote("field.doneOnTint", 0x215C43) }
    static var alert: Color { remote("field.alert", 0xB3382F) }
    static var alertTint: Color { remote("field.alertTint", 0xF9E9E7) }
    static var alertOnTint: Color { remote("field.alertOnTint", 0x93291F) }
    static var partial: Color { remote("field.partial", 0xB07C24) }
    static var partialTint: Color { remote("field.partialTint", 0xF7EEDC) }
    static var partialOnTint: Color { remote("field.partialOnTint", 0x7A5410) }
    static var pending: Color { remote("field.pending", 0x1D4E89) }
    static var draft: Color { remote("field.draft", 0x5B6F86) }
}

enum CommandTheme {
    static var page: Color { remote("command.page", 0x182A47) }
    static var raised: Color { remote("command.raised", 0x213656) }
    static var sunken: Color { remote("command.sunken", 0x122036) }
    static var overlay: Color { remote("command.overlay", 0x2A4168) }
    static var textPrimary: Color { remote("command.textPrimary", 0xF2F6FA) }
    static var textSecondary: Color { remote("command.textSecondary", 0xC3CEDC) }
    static var textMuted: Color { remote("command.textMuted", 0x9FB0C4) }
    static var accent: Color { remote("command.accent", 0x8FBCEB) }
    static var accentFill: Color { remote("command.accentFill", 0x2E6CB4) }
    static var hairline: Color { remote("command.textPrimary", 0xF2F6FA).opacity(0.15) }
    static var strong: Color { remote("command.textPrimary", 0xF2F6FA).opacity(0.45) }
}

private func remote(_ token: String, _ fallback: UInt32) -> Color {
    Color(hex: RemoteConfig.current.color(token, default: fallback))
}

/// PostScript names, not family names. CoreText resolves a family for SwiftUI `Text`, but
/// `UIFont(name:)` returns nil for one, so anything bridged into UIKit silently loses the
/// face. Each weight maps to its own file rather than being synthesised with `.weight()`.
enum TypeScale {
    static let brand = Font.custom("SuezOne-Regular", size: 44)
    static let title = Font.custom("IBMPlexSansHebrew-Bold", size: 22)
    static let section = Font.custom("IBMPlexSansHebrew-SemiBold", size: 17)
    static let body = Font.custom("IBMPlexSansHebrew-Regular", size: 16)
    static let bodyStrong = Font.custom("IBMPlexSansHebrew-SemiBold", size: 16)
    static let label = Font.custom("IBMPlexSansHebrew-Medium", size: 13)
    static let caption = Font.custom("IBMPlexSansHebrew-Regular", size: 12)
    static let stamp = Font.custom("IBMPlexSansHebrew-Bold", size: 12)
    static let numeric = Font.custom("IBMPlexMono-Regular", size: 16)
}

/// UIKit twins for the faces used by text input.
enum UIFontScale {
    static let body = UIFont(name: "IBMPlexSansHebrew-Regular", size: 16)
        ?? .systemFont(ofSize: 16)
    static let numeric = UIFont(name: "IBMPlexMono-Regular", size: 16)
        ?? .monospacedSystemFont(ofSize: 16, weight: .regular)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

extension StampTone {
    var ink: Color {
        switch self {
        case .done: return FieldTheme.done
        case .partial: return FieldTheme.partial
        case .pending: return FieldTheme.pending
        case .draft: return FieldTheme.draft
        case .alert: return FieldTheme.alert
        }
    }

    var tint: Color {
        switch self {
        case .done: return FieldTheme.doneTint
        case .partial: return FieldTheme.partialTint
        case .pending: return FieldTheme.accentSubtle
        case .draft: return FieldTheme.sunken
        case .alert: return FieldTheme.alertTint
        }
    }
}
