//
//  DataSettingsView.swift
//  FootyComparePro
//

import SwiftUI
import SwiftData

/// Data management: exports, usage reset, and destructive actions with
/// confirmation.
struct DataSettingsView: View {

    @Environment(AppContainer.self) private var container

    @State private var confirmResetUsage = false
    @State private var confirmClearFavorites = false
    @State private var confirmClearCustomPlayers = false
    @State private var confirmClearComparisons = false
    @State private var confirmResetAll = false
    @State private var isExportingPlayers = false
    @State private var isExportingFavorites = false
    @State private var isExportingComparisons = false
    @State private var exportDocument: ExportDocument?

    var body: some View {
        let isPremium = container.subscriptionManager.isPremium

        Form {
            Section("Export") {
                Button {
                    prepareExport(.players)
                } label: {
                    Label("Export All Players as CSV", systemImage: exportIcon(isPremium))
                }
                .disabled(!isPremium)
                .platformHelp(isPremium ? "Export every player in the database" : "Pro feature")

                Button {
                    prepareExport(.favorites)
                } label: {
                    Label("Export Favorites as CSV", systemImage: exportIcon(isPremium))
                }
                .disabled(!isPremium)
                .platformHelp(isPremium ? "Export all favorite players" : "Pro feature")

                Button {
                    prepareExport(.comparisons)
                } label: {
                    Label("Export Saved Comparisons as CSV", systemImage: exportIcon(isPremium))
                }
                .disabled(!isPremium)
                .platformHelp(isPremium ? "Export all saved comparisons" : "Pro feature")

                if !isPremium {
                    Button("Unlock Exports with Pro") {
                        container.appState.isShowingPaywall = true
                    }
                    .platformLinkButtonStyle()
                }
            }

            Section("Usage") {
                Button("Reset Comparison Usage") {
                    confirmResetUsage = true
                }
                Text("Resets today's free comparison counter (e.g. for testing).")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            Section("Destructive Actions") {
                Button(role: .destructive) {
                    confirmClearFavorites = true
                } label: {
                    Label("Clear All Favorites", systemImage: "star.slash")
                }

                Button(role: .destructive) {
                    confirmClearCustomPlayers = true
                } label: {
                    Label("Clear All Custom Players", systemImage: "person.crop.circle.badge.minus")
                }

                Button(role: .destructive) {
                    confirmClearComparisons = true
                } label: {
                    Label("Clear Saved Comparisons", systemImage: "clock.badge.xmark")
                }

                Divider()

                Button(role: .destructive) {
                    confirmResetAll = true
                } label: {
                    Label("Reset All Local Data", systemImage: "externaldrive.badge.xmark")
                }
            }
        }
        .formStyle(.grouped)
        .confirmationDialog(
            "Reset today's comparison usage?",
            isPresented: $confirmResetUsage,
            titleVisibility: .visible
        ) {
            Button("Reset Usage") {
                container.settingsViewModel.resetComparisonUsage()
                container.appState.showBanner("Comparison usage reset.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog(
            "Clear all favorites?",
            isPresented: $confirmClearFavorites,
            titleVisibility: .visible
        ) {
            Button("Clear Favorites", role: .destructive) {
                container.settingsViewModel.clearFavorites()
                container.appState.showBanner("Favorites cleared.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog(
            "Delete all custom players?",
            isPresented: $confirmClearCustomPlayers,
            titleVisibility: .visible
        ) {
            Button("Delete All", role: .destructive) {
                container.settingsViewModel.clearCustomPlayers()
                container.appState.showBanner("Custom players cleared.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog(
            "Delete all saved comparisons?",
            isPresented: $confirmClearComparisons,
            titleVisibility: .visible
        ) {
            Button("Delete All", role: .destructive) {
                container.settingsViewModel.clearSavedComparisons()
                container.appState.showBanner("Saved comparisons cleared.")
            }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog(
            "Reset ALL local data?",
            isPresented: $confirmResetAll,
            titleVisibility: .visible
        ) {
            Button("Reset Everything", role: .destructive) {
                container.settingsViewModel.resetAllLocalData()
                container.appState.showBanner("All local data has been reset.")
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently deletes favorites, saved comparisons, usage history, custom players, squads and settings on this Mac.")
        }
        .fileExporter(
            isPresented: $isExportingPlayers,
            document: exportDocument,
            contentType: .commaSeparatedText,
            defaultFilename: "all-players"
        ) { _ in }
        .fileExporter(
            isPresented: $isExportingFavorites,
            document: exportDocument,
            contentType: .commaSeparatedText,
            defaultFilename: "favorites"
        ) { _ in }
        .fileExporter(
            isPresented: $isExportingComparisons,
            document: exportDocument,
            contentType: .commaSeparatedText,
            defaultFilename: "saved-comparisons"
        ) { _ in }
    }

    private enum ExportKind {
        case players, favorites, comparisons
    }

    private func exportIcon(_ isPremium: Bool) -> String {
        isPremium ? "square.and.arrow.up" : "lock.fill"
    }

    private func prepareExport(_ kind: ExportKind) {
        guard container.subscriptionManager.isPremium else {
            container.appState.isShowingPaywall = true
            return
        }
        switch kind {
        case .players:
            exportDocument = ExportDocument(content: ExportService.playersCSV(container.playerRepository.combinedPlayers()))
            isExportingPlayers = true
        case .favorites:
            exportDocument = ExportDocument(content: ExportService.playersCSV(container.favoritesService.favoritePlayers()))
            isExportingFavorites = true
        case .comparisons:
            exportDocument = ExportDocument(content: savedComparisonsCSV())
            isExportingComparisons = true
        }
    }

    /// Combined CSV of every saved comparison snapshot.
    private func savedComparisonsCSV() -> String {
        let descriptor = FetchDescriptor<SavedComparisonRecord>(
            sortBy: [SortDescriptor(\.comparisonDate, order: .reverse)]
        )
        guard let records = try? container.modelContext.fetch(descriptor) else { return "" }
        var lines = ["Player A,Player B,Winner,Score A,Score B,Difference,Date"]
        for record in records {
            let scoreA = record.decodedResult?.scoreA.oneDecimalString ?? "—"
            let scoreB = record.decodedResult?.scoreB.oneDecimalString ?? "—"
            lines.append([
                ExportService.csvField(record.playerAName),
                ExportService.csvField(record.playerBName),
                ExportService.csvField(record.winnerRaw),
                scoreA,
                scoreB,
                record.scoreDifferenceA.oneDecimalString,
                record.comparisonDate.shortFormatted
            ].joined(separator: ","))
        }
        return lines.joined(separator: "\n")
    }
}