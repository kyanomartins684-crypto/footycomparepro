//
//  AppReviewService.swift
//  FootyComparePro
//

import StoreKit
#if canImport(UIKit)
import UIKit
#endif

/// Asks for an App Store rating after meaningful milestones instead of at
/// launch. Harmless no-op outside a production build.
@MainActor
enum AppReviewService {

    private static let launchesKey = "footycompare.review.launches"
    private static let comparisonsKey = "footycompare.review.comparisons"
    private static let lastPromptedKey = "footycompare.review.lastPromptedThreshold"

    /// Call once per app launch.
    static func recordLaunch() {
        let launches = UserDefaults.standard.integer(forKey: launchesKey) + 1
        UserDefaults.standard.set(launches, forKey: launchesKey)
    }

    /// Call after each completed comparison.
    static func recordComparison() {
        let comparisons = UserDefaults.standard.integer(forKey: comparisonsKey) + 1
        UserDefaults.standard.set(comparisons, forKey: comparisonsKey)
        maybePrompt(currentComparisons: comparisons)
    }

    private static func maybePrompt(currentComparisons: Int) {
        let lastPrompted = UserDefaults.standard.integer(forKey: lastPromptedKey)
        let launches = UserDefaults.standard.integer(forKey: launchesKey)
        guard let nextThreshold = Constants.reviewPromptThresholds.first(where: { $0 > lastPrompted }),
              currentComparisons >= nextThreshold,
              launches >= 2 else {
            return
        }
        UserDefaults.standard.set(nextThreshold, forKey: lastPromptedKey)
        #if os(macOS)
        SKStoreReviewController.requestReview()
        #else
        if let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first {
            SKStoreReviewController.requestReview(in: scene)
        }
        #endif
    }
}