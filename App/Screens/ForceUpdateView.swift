import SwiftUI
import UIKit

struct ForceUpdateView: View {
    let update: ForceUpdateRequired

    var body: some View {
        ZStack {
            CommandTheme.page.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("אבן דרך")
                    .font(TypeScale.brand)
                    .foregroundStyle(CommandTheme.textPrimary)
                if !update.messageHe.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(update.messageHe)
                        .font(TypeScale.body)
                        .foregroundStyle(CommandTheme.textSecondary)
                        .multilineTextAlignment(.center)
                }
                PrimaryButton(title: "עדכון גרסה", command: true) {
                    openAppStore()
                }
            }
            .padding(24)
        }
    }

    private func openAppStore() {
        openAppStorePage(update.appStoreUrl)
    }
}

/// Dismissible strip above the app when version.json has a `latestBuild` newer than this
/// one. "לא עכשיו" hides it until a newer build than that is published.
struct SoftUpdateBanner: View {
    let offer: SoftUpdateOffer
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(offer.messageHe)
                .font(TypeScale.caption)
                .foregroundStyle(FieldTheme.textPrimary)
            HStack(spacing: 8) {
                GhostButton(title: "עדכון גרסה") { openAppStorePage(offer.appStoreUrl) }
                GhostButton(title: "לא עכשיו", action: onDismiss)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FieldTheme.accentSubtle)
    }
}

/// The app's App Store page from version.json, or the App Store app until that URL is set.
private func openAppStorePage(_ raw: String?) {
    let page = raw.flatMap { $0.isEmpty ? nil : URL(string: $0) }
    if let url = page ?? URL(string: "itms-apps://apps.apple.com") {
        UIApplication.shared.open(url)
    }
}
