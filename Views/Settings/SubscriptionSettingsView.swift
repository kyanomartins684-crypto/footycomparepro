//
//  SubscriptionSettingsView.swift
//  FootyComparePro
//

import SwiftUI

/// Subscription status and management.
struct SubscriptionSettingsView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var viewModel = container.settingsViewModel

        Form {
            Section("Current Plan") {
                HStack {
                    if viewModel.isPremium {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(AppTheme.accentGold)
                        Text("Pro")
                            .font(.headline)
                        Spacer()
                        PremiumBadgeView(compact: true)
                    } else {
                        Image(systemName: "person")
                            .foregroundStyle(AppTheme.secondaryText)
                        Text("Free")
                            .font(.headline)
                        Spacer()
                        Text("5 comparisons / day")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }

                if viewModel.isPremium {
                    Text("Your subscription is active. Thank you for supporting FootyCompare Pro!")
                        .font(.callout)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }

            if !viewModel.isPremium {
                Section("Upgrade") {
                    Button {
                        container.appState.isShowingPaywall = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "crown.fill")
                            Text("View Pro Plans")
                        }
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(Color(red: 0.12, green: 0.09, blue: 0.02))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(AppTheme.accentGold)
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Text("Unlimited comparisons, unlimited squads, custom player editor, advanced insights and full exports.")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }

            Section("Purchases") {
                Button("Restore Purchases") {
                    Task {
                        await container.subscriptionManager.restorePurchases()
                        container.appState.showBanner(
                            container.subscriptionManager.isPremium
                                ? "Purchases restored. Welcome back to Pro!"
                                : "No previous purchases were found."
                        )
                    }
                }

                if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                    Link("Manage Subscription", destination: url)
                }
            }

            #if DEBUG
            Section("Developer") {
                Toggle("Unlock Pro for local testing", isOn: Binding(
                    get: { container.subscriptionManager.isPremium },
                    set: { container.subscriptionManager.setGraceUnlock($0) }
                ))
                Text("This debug-only switch simulates a Pro subscription without a real App Store purchase.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            #endif

            Section {
                Text("Payments are processed and managed securely by Apple. FootyCompare Pro never sees or stores your payment information. Purchases can be restored on any Mac signed in with the same Apple ID.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .formStyle(.grouped)
    }
}