//
//  PaywallViewModel.swift
//  FootyComparePro
//

import Foundation
import Observation
import StoreKit

/// Purchase flow state for the paywall sheet.
enum PaywallState: Equatable {
    case idle
    case loading
    case purchasing
    case success
    case failure(String)
}

/// Drives the paywall: plans, purchase, restore, errors.
@MainActor
@Observable
final class PaywallViewModel {

    private let container: AppContainer

    var selectedPlan: SubscriptionProductID = .yearly
    var state: PaywallState = .idle

    init(container: AppContainer) {
        self.container = container
    }

    // MARK: - Products

    var products: [Product] { container.subscriptionManager.products }

    var isLoadingProducts: Bool { container.subscriptionManager.isLoadingProducts }

    var hasProducts: Bool { !products.isEmpty }

    func priceLabel(for plan: SubscriptionProductID) -> String {
        container.subscriptionManager.priceLabel(for: plan)
    }

    // MARK: - Actions

    func loadProductsIfNeeded() async {
        await container.subscriptionManager.loadProductsIfNeeded()
    }

    func purchase() async {
        state = .purchasing
        await container.subscriptionManager.purchase(selectedPlan)
        if container.subscriptionManager.isPremium {
            state = .success
        } else if let error = container.subscriptionManager.lastError {
            state = .failure(error.localizedDescription)
        } else {
            state = .idle
        }
    }

    func restore() async {
        state = .loading
        await container.subscriptionManager.restorePurchases()
        if container.subscriptionManager.isPremium {
            state = .success
        } else if let error = container.subscriptionManager.lastError {
            state = .failure(error.localizedDescription)
        } else {
            state = .idle
        }
    }

    func dismiss() {
        container.appState.isShowingPaywall = false
    }
}