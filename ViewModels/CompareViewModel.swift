//
//  CompareViewModel.swift
//  FootyComparePro
//

#if canImport(AppKit)
import AppKit
#endif
import Foundation
import Observation
import SwiftUI
import SwiftData

/// Which comparison slot is being edited.
enum CompareSlot: String, Identifiable, Hashable {
    case a
    case b

    var id: String { rawValue }

    var title: String {
        switch self {
        case .a: "Player A"
        case .b: "Player B"
        }
    }
}

/// Drives the Compare screen: selection, scoring, usage limits, saving.
@MainActor
@Observable
final class CompareViewModel {

    private let container: AppContainer

    // MARK: - Selection

    var selectedAID: String?
    var selectedBID: String?
    var result: ComparisonResult?
    var pickerTarget: CompareSlot?
    var isPickerPresented = false
    var duplicateAttempt = false
    var isExportingCSV = false
    var isExportingReport = false
    var exportDocument: ExportDocument?

    private var lastRecordedKey: String?

    // MARK: - Init

    init(container: AppContainer) {
        self.container = container
    }

    // MARK: - Derived

    var playerA: Player? {
        selectedAID.flatMap { container.playerRepository.player(id: $0) }
    }

    var playerB: Player? {
        selectedBID.flatMap { container.playerRepository.player(id: $0) }
    }

    var isPremium: Bool { container.subscriptionManager.isPremium }

    var remainingFreeComparisons: Int {
        container.usageLimitService.remainingComparisons(isPremium: isPremium) ?? Int.max
    }

    var hasUnlimitedComparisons: Bool { isPremium }

    /// Human-readable remaining-comparisons label for the header.
    var usageLabel: String {
        if isPremium {
            return "Unlimited comparisons — Pro"
        }
        return "\(remainingFreeComparisons) of \(Constants.freeComparisonDailyLimit) free comparisons left today"
    }

    var canSaveComparison: Bool {
        guard playerA != nil, playerB != nil, result != nil else { return false }
        return isPremium || savedComparisonCount < Constants.freeSavedComparisonsLimit
    }

    private var savedComparisonCountCache: Int?

    var savedComparisonCount: Int {
        if let cached = savedComparisonCountCache { return cached }
        let descriptor = FetchDescriptor<SavedComparisonRecord>()
        let count = (try? container.modelContext.fetchCount(descriptor)) ?? 0
        savedComparisonCountCache = count
        return count
    }

    func invalidateSavedComparisonCountCache() {
        savedComparisonCountCache = nil
    }

    var recentPlayers: [Player] {
        container.comparisonService.recentPlayers(
            in: container.playerRepository.combinedPlayers(),
            limit: 6
        )
    }

    var allPlayers: [Player] {
        container.playerRepository.combinedPlayers()
    }

    // MARK: - Selection flow

    func choosePlayer(for slot: CompareSlot) {
        pickerTarget = slot
        isPickerPresented = true
    }

    /// Assigns the picked player to the active slot and recomputes when both
    /// slots are filled. Prevents picking the same player twice.
    func selectPlayer(_ player: Player) {
        guard let target = pickerTarget else { return }

        let otherID = target == .a ? selectedBID : selectedAID
        if player.id == otherID {
            duplicateAttempt = true
            isPickerPresented = false
            return
        }

        container.comparisonService.recordView(playerID: player.id)

        switch target {
        case .a: selectedAID = player.id
        case .b: selectedBID = player.id
        }

        pickerTarget = nil
        isPickerPresented = false
        recomputeIfNeeded()
    }

    func removePlayer(from slot: CompareSlot) {
        switch slot {
        case .a:
            selectedAID = nil
            if selectedBID == nil { result = nil }
        case .b:
            selectedBID = nil
            if selectedAID == nil { result = nil }
        }
    }

    func preset(playerID: String) {
        if selectedAID == nil {
            selectedAID = playerID
        } else if selectedBID == nil, selectedAID != playerID {
            selectedBID = playerID
        }
        recomputeIfNeeded()
    }

    func swapPlayers() {
        let a = selectedAID
        selectedAID = selectedBID
        selectedBID = a
        lastRecordedKey = nil
        recomputeIfNeeded()
    }

    func resetComparison() {
        selectedAID = nil
        selectedBID = nil
        result = nil
        lastRecordedKey = nil
    }

    /// Esc dismisses a temporary selection when appropriate.
    func handleEscape() {
        if result != nil, playerA != nil, playerB != nil {
            resetComparison()
        } else if pickerTarget != nil {
            isPickerPresented = false
        }
    }

    // MARK: - Computation

    private func recomputeIfNeeded() {
        guard let aID = selectedAID, let bID = selectedBID,
              let playerA = container.playerRepository.player(id: aID),
              let playerB = container.playerRepository.player(id: bID) else {
            return
        }

        let key = [aID, bID].sorted().joined(separator: "|")
        if let result, key == lastRecordedKey {
            return
        }

        // Free tier daily limit gate.
        guard container.usageLimitService.canPerformComparison(isPremium: isPremium) else {
            container.appState.isShowingPaywall = true
            return
        }

        let computed = container.comparisonService.computeComparison(playerA: playerA, playerB: playerB)
        result = computed
        lastRecordedKey = key
        container.usageLimitService.recordComparison()
        AppReviewService.recordComparison()
    }

    // MARK: - Saving

    func saveCurrentComparison() {
        guard let result else { return }
        guard canSaveComparison else {
            container.appState.isShowingPaywall = true
            return
        }
        let record = SavedComparisonRecord(
            playerAName: result.playerA.displayName,
            playerBName: result.playerB.displayName,
            winnerRaw: result.winner.rawValue,
            scoreDifferenceA: result.scoreA - result.scoreB,
            resultJSON: encode(result)
        )
        container.modelContext.insert(record)
        do {
            try container.modelContext.save()
            container.appState.showBanner("Comparison saved.")
        } catch {
            container.appState.showBanner("Could not save comparison: \(error.localizedDescription)")
        }
    }

    private func encode(_ result: ComparisonResult) -> String {
        guard let data = try? JSONEncoder().encode(result),
              let string = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return string
    }

    // MARK: - Watchlist

    var watchlistPlayers: [Player] {
        let all = container.playerRepository.combinedPlayers()
        return container.settingsService.watchlistIDs.compactMap { id in
            all.first { $0.id == id }
        }
    }

    func isOnWatchlist(_ player: Player) -> Bool {
        container.settingsService.watchlistIDs.contains(player.id)
    }

    func toggleWatchlist(_ player: Player) {
        var ids = container.settingsService.watchlistIDs
        if let index = ids.firstIndex(of: player.id) {
            ids.remove(at: index)
            container.appState.showBanner("\(player.displayName) removed from watchlist.")
        } else {
            ids.append(player.id)
            container.appState.showBanner("\(player.displayName) added to watchlist.")
        }
        container.settingsService.watchlistIDs = ids
    }

    // MARK: - Share card

    /// Renders the comparison as a PNG card and asks for a save location.
    func exportShareCardPNG() {
        guard let result else { return }
        #if os(macOS)
        let renderer = ImageRenderer(content: ComparisonShareCard(result: result))
        renderer.scale = 2
        guard let image = renderer.nsImage,
              let tiff = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff),
              let png = bitmap.representation(using: .png, properties: [:]) else {
            container.appState.showBanner("Could not render the comparison card.")
            return
        }
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "comparison-card.png"
        panel.allowedContentTypes = [.png]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try png.write(to: url, options: .atomic)
            container.appState.showBanner("Comparison card saved.")
        } catch {
            container.appState.showBanner("Could not save the card: \(error.localizedDescription)")
        }
        #else
        container.appState.showBanner("Use the Share button to save the comparison card.")
        #endif
    }

    // MARK: - Export

    func prepareExportCSV() {
        guard let result else { return }
        guard isPremium else {
            container.appState.isShowingPaywall = true
            return
        }
        exportDocument = ExportDocument(content: ExportService.comparisonCSV(result))
        isExportingCSV = true
    }

    func prepareExportReport() {
        guard let result else { return }
        guard isPremium else {
            container.appState.isShowingPaywall = true
            return
        }
        exportDocument = ExportDocument(content: ExportService.comparisonTextReport(result))
        isExportingReport = true
    }
}