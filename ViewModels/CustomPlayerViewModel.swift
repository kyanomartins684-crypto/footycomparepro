//
//  CustomPlayerViewModel.swift
//  FootyComparePro
//

import Foundation
import Observation

/// Drives the custom player editor form.
@MainActor
@Observable
final class CustomPlayerViewModel {

    private let container: AppContainer

    var form = CustomPlayerForm()
    var errorMessage: String?
    var isEditing = false
    var isDismissed = false

    private var editingRecord: CustomPlayerRecord?
    private var needsPotentialConfirmation = false

    init(container: AppContainer, player: Player? = nil) {
        self.container = container
        if let player {
            load(player)
        }
    }

    // MARK: - Form loading

    func load(_ player: Player) {
        form = CustomPlayerForm(
            firstName: player.firstName,
            lastName: player.lastName,
            age: player.age,
            nationality: player.nationality,
            nationalityFlagEmoji: player.nationalityFlagEmoji,
            clubName: player.club,
            leagueName: player.league,
            primaryPosition: player.position,
            secondaryPosition: player.secondaryPosition,
            shirtNumber: player.shirtNumber,
            clubColorHex: player.clubColorHex,
            overallRating: player.overallRating,
            potentialRating: player.potentialRating,
            pace: player.pace,
            shooting: player.shooting,
            passing: player.passing,
            dribbling: player.dribbling,
            defending: player.defending,
            physical: player.physical,
            goalkeeping: player.goalkeeping,
            heightCentimeters: player.heightCentimeters,
            weightKilograms: player.weightKilograms,
            preferredFoot: player.preferredFoot,
            profileSymbolName: player.profileSymbolName,
            biography: player.biography,
            strengths: player.strengths,
            weaknesses: player.weaknesses,
            playStyleTags: player.playStyleTags
        )
        isEditing = true
        editingRecord = container.customPlayerService.record(forPlayerID: player.id)
    }

    // MARK: - Tag helpers

    /// Tag lists are edited as comma-separated text fields.
    var strengthsText: String {
        get { form.strengths.joined(separator: ", ") }
        set { form.strengths = Self.parseTags(newValue) }
    }

    var weaknessesText: String {
        get { form.weaknesses.joined(separator: ", ") }
        set { form.weaknesses = Self.parseTags(newValue) }
    }

    var playStyleTagsText: String {
        get { form.playStyleTags.joined(separator: ", ") }
        set { form.playStyleTags = Self.parseTags(newValue) }
    }

    static func parseTags(_ text: String) -> [String] {
        text.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    // MARK: - Validation & saving

    /// Returns an error message when the form is invalid, otherwise `nil`.
    func validationMessage(allowLowPotential: Bool = false) -> String? {
        do {
            try CustomPlayerValidator.validate(form, allowLowPotential: allowLowPotential)
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    /// Saves the form. When the potential rule is violated, returns
    /// `needsConfirmation = true` so the UI can ask before proceeding.
    func save(allowLowPotential: Bool = false) -> Bool {
        errorMessage = nil
        let lowPotential = form.potentialRating < form.overallRating
        if lowPotential && !allowLowPotential {
            needsPotentialConfirmation = true
            return false
        }
        needsPotentialConfirmation = false

        do {
            if let editingRecord {
                try container.customPlayerService.updatePlayer(editingRecord, with: form)
            } else {
                let record = try container.customPlayerService.createPlayer(from: form)
                editingRecord = record
            }
            container.playerRepository.refreshCustomPlayers()
            container.appState.showBanner(isEditing ? "Player updated." : "Player created.")
            isDismissed = true
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Whether the save attempt needs a low-potential confirmation dialog.
    func consumePotentialConfirmation() -> Bool {
        let needs = needsPotentialConfirmation
        needsPotentialConfirmation = false
        return needs
    }

    func deleteEditingPlayer() {
        guard let editingRecord else { return }
        container.customPlayerService.deletePlayer(editingRecord)
        container.playerRepository.refreshCustomPlayers()
        container.appState.showBanner("Player deleted.")
        isDismissed = true
    }

    /// Delete action used from inside the editor sheet.
    func confirmDeleteInEditor() {
        deleteEditingPlayer()
    }

    func resetForm() {
        form = CustomPlayerForm()
        errorMessage = nil
        isEditing = false
        editingRecord = nil
    }

    // MARK: - Deletion confirmation

    /// Player waiting for delete confirmation (set from context menus).
    var pendingDeletionPlayer: Player?

    func requestDelete(_ player: Player) {
        pendingDeletionPlayer = player
    }

    func confirmDelete() {
        guard let player = pendingDeletionPlayer,
              let record = container.customPlayerService.record(forPlayerID: player.id) else {
            pendingDeletionPlayer = nil
            return
        }
        container.customPlayerService.deletePlayer(record)
        container.playerRepository.refreshCustomPlayers()
        container.appState.showBanner("\(player.displayName) deleted.")
        pendingDeletionPlayer = nil
    }

    func cancelDelete() {
        pendingDeletionPlayer = nil
    }
}