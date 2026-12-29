//
//  SubscriptionManager.swift
//  FootyComparePro
//

import Foundation
import Observation
import StoreKit

/// Errors produced by the subscription system.
enum SubscriptionError: LocalizedError {
    case storeUnavailable(Error)
    case purchaseFailed(Error)
    case verificationFailed
    case restoreFailed(Error)
    case productUnavailable

    var errorDescription: String? {
        switch self {
        case .storeUnavailable(let error):
            "The App Store could not be reached: \(error.localizedDescription)"
        case .purchaseFailed(let error):
            "The purchase could not be completed: \(error.localizedDescription)"
        case .verificationFailed:
            "Apple could not verify this transaction."
        case .restoreFailed(let error):
            "Purchases could not be restored: \(error.localizedDescription)"
        case .productUnavailable:
            "The selected plan is not available right now."
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .storeUnavailable:
            "Check your internet connection and try again."
        case .purchaseFailed:
            "Please try again. Your payment details are managed by Apple."
        case .verificationFailed:
            "Contact support if the problem continues."
        case .restoreFailed:
            "Make sure you are signed in to the App Store with the account used for the purchase."
        case .productUnavailable:
            "Try again in a moment or choose the other plan."
        }
    }
}

/// StoreKit 2 subscription manager. Safe to run without any StoreKit
/// configuration: products simply load as empty and the app stays in Free mode.
@MainActor
@Observable
final class SubscriptionManager {

    // MARK: - Public state

    private(set) var products: [Product] = []
    private(set) var isPremium = false
    private(set) var isLoadingProducts = false
    private(set) var isPurchasing = false
    var lastError: SubscriptionError?

    /// Product IDs confirmed purchased on this device, cached offline.
    private(set) var purchasedProductIDs: Set<String> = []

    // MARK: - Private

    private let purchasedIDsKey = "footycompare.purchasedProductIDs"
    private let graceUnlockKey = "footycompare.pro.graceUnlocked"
    private var transactionListenerTask: Task<Void, Never>?

    // MARK: - Init

    init() {
        restoreCachedEntitlements()
        startTransactionListener()
    }

    /// Restores the last known entitlement state from disk so the app works
    /// offline without contacting the App Store.
    private func restoreCachedEntitlements() {
        let ids = UserDefaults.standard.stringArray(forKey: purchasedIDsKey) ?? []
        purchasedProductIDs = Set(ids)
        isPremium = !purchasedProductIDs.isEmpty || UserDefaults.standard.bool(forKey: graceUnlockKey)
    }

    private func startTransactionListener() {
        transactionListenerTask = Task { [weak self] in
            for await result in Transaction.updates {
                guard let self else { continue }
                if case .verified(let transaction) = result {
                    await transaction.finish()
                }
                await self.updateEntitlements()
            }
        }
    }

    // MARK: - Loading

    /// Loads the two subscription products. Never throws — on failure the app
    /// simply stays in Free mode with a friendly error banner.
    func loadProductsIfNeeded() async {
        guard products.isEmpty, !isLoadingProducts else { return }
        isLoadingProducts = true
        defer { isLoadingProducts = false }
        do {
            let loaded = try await Product.products(for: SubscriptionProductID.all)
            products = loaded.sorted {
                ($0.price, $0.id) < ($1.price, $1.id)
            }
            lastError = nil
        } catch {
            lastError = .storeUnavailable(error)
        }
    }

    func product(for id: SubscriptionProductID) -> Product? {
        products.first { $0.id == id.rawValue }
    }

    // MARK: - Purchasing

    func purchase(_ plan: SubscriptionProductID) async {
        guard !isPurchasing else { return }
        guard let product = product(for: plan) else {
            lastError = .productUnavailable
            return
        }
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    await transaction.finish()
                    lastError = nil
                case .unverified:
                    lastError = .verificationFailed
                }
            case .userCancelled, .pending:
                lastError = nil
            @unknown default:
                lastError = nil
            }
            await updateEntitlements()
        } catch {
            lastError = .purchaseFailed(error)
        }
    }

    // MARK: - Restoring

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            lastError = nil
        } catch {
            lastError = .restoreFailed(error)
        }
        await updateEntitlements()
    }

    // MARK: - Entitlements

    /// Recomputes the Pro entitlement from the App Store and caches it.
    func updateEntitlements() async {
        var ids: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                ids.insert(transaction.productID)
            }
        }
        purchasedProductIDs = ids
        UserDefaults.standard.set(Array(ids), forKey: purchasedIDsKey)
        isPremium = !ids.isEmpty || UserDefaults.standard.bool(forKey: graceUnlockKey)
    }

    /// Offline/testing override: lets development builds simulate Pro without a
    /// StoreKit configuration. Not exposed in the shipped UI.
    func setGraceUnlock(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: graceUnlockKey)
        isPremium = enabled || !purchasedProductIDs.isEmpty
    }

    // MARK: - Helpers

    func priceLabel(for plan: SubscriptionProductID) -> String {
        product(for: plan)?.displayPrice ?? "Unavailable"
    }
}