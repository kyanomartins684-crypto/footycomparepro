//
//  AboutView.swift
//  FootyComparePro
//

import SwiftUI

/// About panel with version info, description and legal pages.
struct AboutView: View {

    @State private var isShowingPrivacy = false
    @State private var isShowingTerms = false

    var body: some View {
        ScrollView {
            aboutContent
                .frame(maxWidth: .infinity)
                .padding(30)
        }
        .sheet(isPresented: $isShowingPrivacy) {
            PrivacyPolicyView()
        }
        .sheet(isPresented: $isShowingTerms) {
            TermsOfUseView()
        }
    }

    private var aboutContent: some View {
        VStack(spacing: 16) {
            // Real app icon from the asset catalog (fall back to the crown symbol).
            Group {
                if let icon = PlatformApp.iconImage {
                    Image(platformImage: icon)
                        .resizable()
                        .interpolation(.high)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.accentBlue, Color(hex: "#0B4F8A")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Image(systemName: "crown.fill")
                            .font(.system(size: 44, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .frame(width: 96, height: 96)
            .accessibilityLabel("FootyCompare Pro icon")

            Text(Constants.appName)
                .font(.title2.weight(.bold))
                .foregroundStyle(AppTheme.primaryText)

            Text("Version \(AppInfo.versionString)")
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)

            Text(Constants.appDescription)
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)

            Text(Constants.copyrightText)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)

            VStack(spacing: 4) {
                Text(Constants.developerName)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryText)
                Text(Constants.developerAddress)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                if let mailURL = URL(string: "mailto:\(Constants.supportEmail)") {
                    Link(Constants.supportEmail, destination: mailURL)
                        .font(.caption)
                }
            }

            HStack(spacing: 12) {
                Button("Privacy Policy") {
                    isShowingPrivacy = true
                }
                Button("Terms of Use") {
                    isShowingTerms = true
                }
            }
            .buttonStyle(.bordered)
        }
    }
}