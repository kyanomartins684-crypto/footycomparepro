//
//  PlayerDetailViewModel.swift
//  FootyComparePro
//

import Foundation
import Observation

/// Drives the full player profile sheet.
@MainActor
@Observable
final class PlayerDetailViewModel {

    private let container: AppContainer

    var currentPlayerID: String

    init(container: AppContainer, playerID: String) {
        self.container = container
        self.currentPlayerID = playerID
    }

    func show(playerID: String) {
        currentPlayerID = playerID
        container.comparisonService.recordView(playerID: playerID)
    }

    func loadPlayerIfNeeded(playerID: String) async {
        guard playerID == currentPlayerID else { return }
        _ = container.playerRepository.player(id: playerID)
    }

    var player: Player? {
        container.playerRepository.player(id: currentPlayerID)
    }

    var isFavorite: Bool {
        guard let player else { return false }
        return container.favoritesService.isFavorite(playerID: player.id)
    }

    func toggleFavorite() {
        guard let player else { return }
        container.favoritesService.toggleFavorite(player)
    }

    var relatedPlayers: [Player] {
        guard let player else { return [] }
        return container.comparisonService.similarPlayers(
            to: player,
            in: container.playerRepository.combinedPlayers(),
            limit: 6
        )
    }

    // MARK: - Insights (deterministic, no AI)

    /// Top three attributes by value.
    var topStrengths: [PlayerAttribute] {
        guard let player else { return [] }
        return player.primaryAttributes.sorted { $0.value > $1.value }.prefix(3).map { $0 }
    }

    /// The two weakest attributes.
    var developmentAreas: [PlayerAttribute] {
        guard let player else { return [] }
        return player.primaryAttributes.sorted { $0.value < $1.value }.prefix(2).map { $0 }
    }

    /// One-paragraph readable summary of the profile.
    var summaryText: String {
        guard let player else { return "" }
        let category = player.ratingCategory
        var parts: [String] = []

        if player.isGoalkeeper {
            parts.append("A \(category.title.lowercased()) shot-stopper with a \(player.goalkeeping)-rated goalkeeping ability and an overall of \(player.overallRating).")
            if player.goalkeeping >= 85 {
                parts.append("Commanding between the posts and comfortable organizing the back line.")
            } else if player.goalkeeping >= 75 {
                parts.append("Reliable presence in goal with room to grow into an elite keeper.")
            } else {
                parts.append("Developing shot-stopper whose fundamentals still need polish.")
            }
        } else {
            let best = topStrengths.first
            let bestName = best?.key.displayName.lowercased() ?? "attributes"
            let bestValue = best?.value ?? 0
            parts.append("A \(category.title.lowercased()) \(player.position.displayName.lowercased()) with an overall of \(player.overallRating), strongest in \(bestName) (\(bestValue)).")
            if player.pace >= 85 {
                parts.append("Blistering pace makes him a constant threat in transition.")
            }
            if player.dribbling >= 85 {
                parts.append("Exceptional on the ball in tight spaces.")
            }
            if player.passing >= 85 {
                parts.append("A creative passer who can unlock deep defenses.")
            }
            if player.physical >= 85 {
                parts.append("Physically dominant in duels and set pieces.")
            }
            if player.defending >= 80 && !player.isGoalkeeper {
                parts.append("Works hard without the ball and contributes defensively.")
            }
            if parts.count == 1 {
                parts.append("A well-rounded performer whose game will improve with experience.")
            }
        }
        if player.age <= 21 {
            parts.append("At \(player.age), he is one of the younger profiles in the database with notable upside.")
        } else if player.age >= 32 {
            parts.append("At \(player.age), experience is his edge — a steady, reliable leader.")
        }
        return parts.joined(separator: " ")
    }

    /// Suggested roles based on position and profile.
    var suggestedRoles: [String] {
        guard let player else { return [] }
        var roles: [String] = []
        switch player.position {
        case .goalkeeper:
            roles.append(player.goalkeeping >= 85 ? "Sweeper Keeper" : "Traditional Shot-Stopper")
        case .rightBack, .leftBack:
            roles.append(player.pace >= 80 ? "Attacking Full-Back" : "Balanced Full-Back")
            if player.defending >= 80 { roles.append("Defensive Full-Back") }
        case .centreBack:
            roles.append(player.passing >= 75 ? "Ball-Playing Defender" : "No-Nonsense Defender")
            if player.physical >= 85 { roles.append("Aerial Anchor") }
        case .defensiveMidfielder:
            roles.append("Shield in Front of Defense")
            if player.passing >= 80 { roles.append("Deep-Lying Playmaker") }
        case .centralMidfielder:
            roles.append(player.pace >= 78 ? "Box-to-Box Engine" : "Tempo Controller")
        case .attackingMidfielder:
            roles.append("Creative Number 10")
            if player.shooting >= 80 { roles.append("Second Striker") }
        case .rightWinger, .leftWinger:
            roles.append(player.pace >= 85 ? "Speedster Winger" : "Wide Playmaker")
            if player.dribbling >= 85 { roles.append("Inside Forward") }
        case .striker:
            roles.append(player.physical >= 82 ? "Target Man" : "Poacher")
            if player.pace >= 82 { roles.append("Pressing Forward") }
        }
        return roles
    }

    var insightParagraphs: [String] {
        guard player != nil else { return [] }
        var paragraphs = [summaryText]
        if !topStrengths.isEmpty {
            let names = topStrengths.map { "\($0.key.displayName) (\($0.value))" }.joined(separator: ", ")
            paragraphs.append("Top strengths: \(names).")
        }
        if !developmentAreas.isEmpty {
            let names = developmentAreas.map { "\($0.key.displayName) (\($0.value))" }.joined(separator: ", ")
            paragraphs.append("Areas to develop: \(names).")
        }
        return paragraphs
    }

    // MARK: - Actions

    func exportSummary() {
        guard let player else { return }
        if !container.subscriptionManager.isPremium {
            container.appState.isShowingPaywall = true
            return
        }
        ExportService.presentSavePanel(
            content: ExportService.playerSummaryText(player),
            defaultName: "\(player.displayName) - Summary.txt",
            isCSV: false
        ) { [container] error in
            container.appState.showBanner(error.localizedDescription)
        }
    }

    func openInCompare() {
        guard let player else { return }
        container.compareViewModel.preset(playerID: player.id)
        container.appState.profileRequest = nil
        container.appState.selectedSection = .compare
    }
}