//
//  SubscriptionPlan.swift
//  FootyComparePro
//

import Foundation

/// The two access tiers in the app.
enum SubscriptionPlan: String, CaseIterable, Identifiable, Hashable, Sendable {
    case free
    case pro

    var id: String { rawValue }

    var title: String {
        switch self {
        case .free: "Free"
        case .pro: "Pro"
        }
    }
}

/// StoreKit 2 product identifiers for the Pro subscription.
enum SubscriptionProductID: String, CaseIterable, Identifiable, Sendable {
    case monthly = "com.kyanomartins.footycomparepro.monthly"
    case yearly = "com.kyanomartins.footycomparepro.yearly"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .monthly: "Monthly"
        case .yearly: "Yearly"
        }
    }

    /// Set of every product ID, used for a single StoreKit product request.
    static var all: Set<String> {
        Set(allCases.map(\.rawValue))
    }
}