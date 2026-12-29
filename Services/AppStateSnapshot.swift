//  AppStateSnapshot.swift
//  FootyComparePro
//

import Foundation

/// A value-type snapshot of the parts of app state that drive view identity.
/// Using a plain struct avoids touching the observable object until the next
/// real change, which cuts needless SwiftUI view recomputation.
struct AppStateSnapshot: Equatable {

    let selectedSectionRaw: String?
    let showFiltersInspector: Bool
    let isShowingPaywall: Bool
    let isCreatingCustomPlayer: Bool
    let editingPlayerID: String?
    let profileRequestID: UUID?
    let bannerMessage: String?

    @MainActor
    init(appState: AppState) {
        self.selectedSectionRaw = appState.selectedSection.rawValue
        self.showFiltersInspector = appState.showFiltersInspector
        self.isShowingPaywall = appState.isShowingPaywall
        self.isCreatingCustomPlayer = appState.isCreatingCustomPlayer
        self.editingPlayerID = appState.editingPlayer?.id
        self.profileRequestID = appState.profileRequest?.id
        self.bannerMessage = appState.bannerMessage
    }
}
