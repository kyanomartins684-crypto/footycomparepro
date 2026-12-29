//
//  TermsOfUseView.swift
//  FootyComparePro
//

import SwiftUI

/// In-app terms of use. Replace the placeholder text with your real terms
/// before App Store submission (a hosted URL is required by Apple).
struct TermsOfUseView: View {

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Terms of Use")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .buttonStyle(.plain)
                .platformHelp("Close")
                .accessibilityLabel("Close terms of use")
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    termsParagraph(
                        "1. Content: All players, clubs, leagues and statistics in FootyCompare Pro are original fictional content created for entertainment and scouting practice. They do not represent real people, teams or official ratings."
                    )
                    termsParagraph(
                        "2. License: FootyCompare Pro grants you a personal, non-transferable license to use the app for its intended purpose. You may not redistribute, reverse engineer or resell the app or its content."
                    )
                    termsParagraph(
                        "3. Subscriptions: Pro subscriptions are billed through the App Store on a monthly or yearly basis and renew automatically until cancelled. Manage or cancel anytime in System Settings → Apple ID → Subscriptions."
                    )
                    termsParagraph(
                        "4. No Guarantees: The app's analysis, comparisons and insights are algorithmic estimates for entertainment and planning purposes. FootyCompare Pro makes no claims about real-world player performance and provides no guarantees of any outcome."
                    )
                    termsParagraph(
                        "5. Liability: The app is provided “as is” without warranties of any kind. To the maximum extent permitted by law, the developer is not liable for any damages arising from use of the app."
                    )
                    termsParagraph(
                        "6. Contact: Questions about these terms can be sent to \(Constants.supportEmail). The app is operated by \(Constants.developerName), \(Constants.developerAddress), Netherlands."
                    )
                    termsParagraph(
                        "7. Governing law: These terms are governed by the laws of the Netherlands."
                    )
                    termsParagraph(
                        "Last updated: \(Constants.legalLastUpdated)."
                    )
                }
            }
        }
        .padding(24)
        .frame(width: 520, height: 480)
        .background(AppTheme.appBackground)
    }

    private func termsParagraph(_ text: String) -> some View {
        Text(text)
            .font(.callout)
            .foregroundStyle(AppTheme.primaryText)
            .fixedSize(horizontal: false, vertical: true)
    }
}