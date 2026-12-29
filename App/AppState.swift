//
//  AppState.swift
//  FootyComparePro
//

import Foundation
import Observation
import SwiftUI

/// The top-level navigation destinations shown in the sidebar.
enum SidebarSection: String, CaseIterable, Identifiable, Hashable {
    case home
    case compare
    case teamCompare
    case squadBuilder
    case favorites
    case career
    case manager
    case customPlayers
    case savedComparisons
    case about
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .compare: "Compare"
        case .teamCompare: "Team vs Team"
        case .squadBuilder: "Squad"
        case .favorites: "Favourites"
        case .career: "Career"
        case .manager: "Manager"
        case .customPlayers: "Custom Players"
        case .savedComparisons: "Saved Comparisons"
        case .about: "About"
        case .settings: "Settings"
        }
    }

    var symbolName: String {
        switch self {
        case .home: "house.fill"
        case .compare: "arrow.left.arrow.right"
        case .teamCompare: "building.2.fill"
        case .squadBuilder: "person.3.fill"
        case .favorites: "star.fill"
        case .career: "figure.soccer"
        case .manager: "whistle.fill"
        case .customPlayers: "person.crop.circle.badge.plus"
        case .savedComparisons: "clock.arrow.circlepath"
        case .about: "info.circle.fill"
        case .settings: "gearshape.fill"
        }
    }

    /// Sections shown in the main sidebar group, in Football Manager order.
    static let primarySections: [SidebarSection] = [
        .home, .compare, .teamCompare, .squadBuilder, .favorites, .career, .manager, .about
    ]

    /// Secondary tools shown below the main group.
    static let secondarySections: [SidebarSection] = [
        .customPlayers, .savedComparisons, .settings
    ]
}

/// Identifiable wrapper so a player profile sheet can be driven by `sheet(item:)`.
struct ProfileRequest: Identifiable, Hashable {
    let id = UUID()
    let playerID: String
}

/// Global, observable app state: current section, sheets, banners and the
/// shared toolbar search text.
@MainActor
@Observable
final class AppState {

    var selectedSection: SidebarSection = .home
    var globalSearchText = ""
    var showFiltersInspector = false

    // MARK: - Sheets

    var isShowingPaywall = false
    var isCreatingCustomPlayer = false
    var isShowingTutorial = false
    var editingPlayer: Player?
    var profileRequest: ProfileRequest?

    // MARK: - Banner

    var bannerMessage: String?

    /// The last snapshot used to avoid needless view invalidation.
    private var lastSnapshot: AppStateSnapshot?

    /// Shows a short-lived, non-blocking confirmation banner.
    func showBanner(_ message: String) {
        bannerMessage = message
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if self?.bannerMessage == message {
                self?.bannerMessage = nil
            }
        }
    }

    func dismissBanner() {
        bannerMessage = nil
        lastSnapshot = nil
    }

    func snapshot() -> AppStateSnapshot {
        let current = AppStateSnapshot(appState: self)
        if lastSnapshot == current {
            return lastSnapshot!
        }
        lastSnapshot = current
        return current
    }

    // MARK: - Convenience

    func openPaywall() {
        isShowingPaywall = true
    }

    func openProfile(playerID: String) {
        self.profileRequest = ProfileRequest(playerID: playerID)
    }
}