//
//  PrivacyPolicyView.swift
//  FootyComparePro
//

import SwiftUI

/// In-app privacy policy. Replace the placeholder text with your real policy
/// before App Store submission (a hosted URL is required by Apple).
struct PrivacyPolicyView: View {

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Privacy Policy")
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
                .accessibilityLabel("Close privacy policy")
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    privacyParagraph(
                        "Who we are: FootyCompare Pro is made and operated by \(Constants.developerName), \(Constants.developerAddress), Netherlands."
                    )
                    privacyParagraph(
                        "FootyCompare Pro is designed to work entirely offline. The app does not create an account, does not require login, and does not transmit your data to any server."
                    )
                    privacyParagraph(
                        "Local Data: Your favorites, saved comparisons, squads, custom players, settings and usage history are stored only in the app's own local database on your Mac."
                    )
                    privacyParagraph(
                        "Purchases: Subscription purchases are processed by Apple through the App Store. FootyCompare Pro never sees or stores payment information, and never records what you purchase."
                    )
                    privacyParagraph(
                        "Analytics: The app collects no analytics and no advertising identifiers. There are no third-party SDKs."
                    )
                    privacyParagraph(
                        "Contact: Questions about privacy can be sent to \(Constants.supportEmail)."
                    )
                    privacyParagraph(
                        "Last updated: \(Constants.legalLastUpdated)."
                    )
                }
            }
        }
        .padding(24)
        .frame(width: 520, height: 480)
        .background(AppTheme.appBackground)
    }

    private func privacyParagraph(_ text: String) -> some View {
        Text(text)
            .font(.callout)
            .foregroundStyle(AppTheme.primaryText)
            .fixedSize(horizontal: false, vertical: true)
    }
}