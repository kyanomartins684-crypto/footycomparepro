//
//  PaywallView.swift
//  FootyComparePro
//

import SwiftUI

/// The Pro upgrade sheet: dark navy + gold, monthly/yearly plans, restore,
/// terms and privacy.
struct PaywallView: View {

    @Environment(AppContainer.self) private var container
    @Environment(\.dismiss) private var dismiss

    @State private var isShowingPrivacy = false
    @State private var isShowingTerms = false

    var body: some View {
        @Bindable var viewModel = container.paywallViewModel

        VStack(spacing: 0) {
            header(viewModel)

            ScrollView {
                VStack(spacing: 22) {
                    heroSection
                    planSection(viewModel)
                    actionSection(viewModel)
                    legalSection
                }
                .padding(28)
            }
        }
        .frame(width: 560, height: 700)
        .background(
            LinearGradient(
                colors: [
                    AppTheme.appBackground,
                    Color(hex: "#0A1220"),
                    Color(hex: "#101B2E")
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .task(id: container.appState.isShowingPaywall) {
            if viewModel.products.isEmpty {
                await viewModel.loadProductsIfNeeded()
            }
        }
        .onChange(of: viewModel.state) { _, state in
            if state == .success {
                dismiss()
            }
        }
        .sheet(isPresented: $isShowingPrivacy) {
            PrivacyPolicyView()
        }
        .sheet(isPresented: $isShowingTerms) {
            TermsOfUseView()
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: - Header

    private func header(_ viewModel: PaywallViewModel) -> some View {
        HStack {
            Text("FootyCompare Pro")
                .font(.callout.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryText)
            Spacer()
            Button {
                viewModel.dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .buttonStyle(.plain)
            .platformHelp("Close")
            .accessibilityLabel("Close paywall")
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.accentGold.opacity(0.14))
                Circle()
                    .strokeBorder(AppTheme.accentGold.opacity(0.6), lineWidth: 1.5)
                Image(systemName: "crown.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(AppTheme.accentGold)
            }
            .frame(width: 84, height: 84)
            .accessibilityHidden(true)

            Text("Unlock Your Full Football Toolkit")
                .font(.title.weight(.bold))
                .foregroundStyle(.white)

            Text("Compare without limits, build squads, create players, and export your insights.")
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)
        }
    }

    // MARK: - Features

    private var featureList: some View {
        VStack(alignment: .leading, spacing: 10) {
            featureRow("Unlimited player comparisons")
            featureRow("Unlimited saved comparisons")
            featureRow("Unlimited squad builds")
            featureRow("Custom player editor")
            featureRow("Advanced player insights")
            featureRow("CSV and text exports")
            featureRow("No ads")
        }
    }

    private func featureRow(_ title: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(AppTheme.accentGold)
                .accessibilityHidden(true)
            Text(title)
                .font(.callout)
                .foregroundStyle(.white)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Plans

    private func planSection(_ viewModel: PaywallViewModel) -> some View {
        HStack(spacing: 14) {
            planCard(
                plan: .monthly,
                price: viewModel.priceLabel(for: .monthly),
                detail: "Billed monthly. Cancel anytime.",
                isBestValue: false,
                viewModel: viewModel
            )
            planCard(
                plan: .yearly,
                price: viewModel.priceLabel(for: .yearly),
                detail: "Billed once a year. Cancel anytime.",
                isBestValue: true,
                viewModel: viewModel
            )
        }
    }

    private func planCard(
        plan: SubscriptionProductID,
        price: String,
        detail: String,
        isBestValue: Bool,
        viewModel: PaywallViewModel
    ) -> some View {
        let isSelected = viewModel.selectedPlan == plan
        return Button {
            viewModel.selectedPlan = plan
        } label: {
            VStack(spacing: 8) {
                if isBestValue {
                    Text("BEST VALUE")
                        .font(.caption2.weight(.heavy))
                        .tracking(1)
                        .foregroundStyle(AppTheme.accentGold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(AppTheme.accentGold.opacity(0.18)))
                } else {
                    Color.clear.frame(height: 22)
                }

                Text(plan.displayName)
                    .font(.headline)
                    .foregroundStyle(.white)

                Text(price)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(isBestValue ? AppTheme.accentGold : .white)
                    .frame(minHeight: 28)

                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? AppTheme.accentGold.opacity(0.10) : Color.white.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(
                        isSelected ? AppTheme.accentGold : AppTheme.separatorColor,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityLabel("\(plan.displayName) plan, \(price)")
    }

    // MARK: - Actions

    @ViewBuilder
    private func actionSection(_ viewModel: PaywallViewModel) -> some View {
        switch viewModel.state {
        case .loading, .purchasing:
            ProgressView(viewModel.state == .purchasing ? "Processing purchase…" : "Restoring purchases…")
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
        case .failure(let message):
            VStack(spacing: 10) {
                ErrorBannerView(message: message, severity: .error) {
                    viewModel.state = .idle
                }
                purchaseButton(viewModel)
            }
        case .success:
            VStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(AppTheme.accentGreen)
                Text("Welcome to Pro!")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            .padding(.vertical, 10)
        case .idle:
            VStack(spacing: 10) {
                if viewModel.hasProducts {
                    purchaseButton(viewModel)
                } else if viewModel.isLoadingProducts {
                    ProgressView("Loading plans…")
                        .frame(maxWidth: .infinity)
                } else {
                    VStack(spacing: 6) {
                        Text("Plans are not available right now.")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(.white)
                        Text("Check your internet connection and try again. You can keep using the free features in the meantime.")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                        #if DEBUG
                        Text("Developer: create com.kyanomartins.footycomparepro.monthly and com.kyanomartins.footycomparepro.yearly in App Store Connect, or choose FootyComparePro.storekit in the scheme.")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.secondaryText.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 4)
                        #endif
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.05)))

                    Button {
                        Task { await viewModel.loadProductsIfNeeded() }
                    } label: {
                        Label("Try Again", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(.bordered)
                }

                Button("Restore Purchases") {
                    Task { await viewModel.restore() }
                }
                .buttonStyle(.plain)
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)
                .platformHelp("Restore a purchase made with this Apple ID")
            }
        }
    }

    private func purchaseButton(_ viewModel: PaywallViewModel) -> some View {
        Button {
            Task { await viewModel.purchase() }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "crown.fill")
                Text("Upgrade to Pro · \(viewModel.priceLabel(for: viewModel.selectedPlan))")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .buttonStyle(.borderedProminent)
        .tint(AppTheme.accentGold)
        .disabled(viewModel.isLoadingProducts)
        .platformHelp("Start your subscription — billed by Apple")
    }

    // MARK: - Legal

    private var legalSection: some View {
        VStack(spacing: 8) {
            HStack(spacing: 16) {
                Button("Terms of Use") {
                    isShowingTerms = true
                }
                Button("Privacy Policy") {
                    isShowingPrivacy = true
                }
            }
            .buttonStyle(.plain)
            .font(.caption)
            .foregroundStyle(AppTheme.secondaryText)

            Text("Subscriptions renew automatically until cancelled. Payments are processed and managed by Apple — FootyCompare Pro never sees your payment details.")
                .font(.caption2)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)
        }
    }
}

#Preview {
    PaywallView()
        .frame(width: 560, height: 700)
}