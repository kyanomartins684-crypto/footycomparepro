//
//  SavedComparisonsView.swift
//  FootyComparePro
//

import SwiftData
import SwiftUI

/// Saved comparison history.
struct SavedComparisonsView: View {

    enum SortOption: String, CaseIterable, Identifiable {
        case newest, oldest, largestDifference, playerName

        var id: String { rawValue }

        var title: String {
            switch self {
            case .newest: "Newest"
            case .oldest: "Oldest"
            case .largestDifference: "Largest Difference"
            case .playerName: "Player Name"
            }
        }
    }

    @Environment(AppContainer.self) private var container
    @Query(sort: \SavedComparisonRecord.comparisonDate, order: .reverse)
    private var records: [SavedComparisonRecord]

    @State private var searchText = ""
    @State private var sortOption: SortOption = .newest
    @State private var selectedRecord: SavedComparisonRecord?
    @State private var pendingDelete: SavedComparisonRecord?
    @State private var isExportingCSV = false
    @State private var isExportingReport = false
    @State private var exportDocument: ExportDocument?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header

            if filteredRecordSnapshot.isEmpty {
                EmptyStateView(
                    icon: "clock.arrow.circlepath",
                    title: records.isEmpty ? "No saved comparisons" : "No matches",
                    message: records.isEmpty
                        ? "Complete a comparison and press Save to keep it here for later."
                        : "Try a different search term.",
                    actionTitle: records.isEmpty ? "Open Compare" : nil,
                    action: records.isEmpty
                        ? { container.appState.selectedSection = .compare }
                        : nil
                )
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 360, maximum: 460), spacing: 14)],
                        spacing: 14
                    ) {
                        ForEach(filteredRecordSnapshot.records) { record in
                            savedComparisonCard(record)
                        }
                    }
                }
            }
        }
        .padding(24)
        .sheet(item: $selectedRecord) { record in
            SavedComparisonDetailView(record: record)
        }
        .confirmationDialog(
            "Delete this comparison?",
            isPresented: Binding(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let pendingDelete {
                    container.modelContext.delete(pendingDelete)
                    try? container.modelContext.save()
                    container.homeViewModel.refreshCountsIfNeeded()
                }
                pendingDelete = nil
            }
            Button("Cancel", role: .cancel) {
                pendingDelete = nil
            }
        } message: {
            Text("This removes the saved comparison permanently.")
        }
        .fileExporter(
            isPresented: $isExportingCSV,
            document: exportDocument,
            contentType: .commaSeparatedText,
            defaultFilename: "saved-comparison"
        ) { _ in }
        .fileExporter(
            isPresented: $isExportingReport,
            document: exportDocument,
            contentType: .plainText,
            defaultFilename: "saved-comparison-report"
        ) { _ in }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Saved Comparisons")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                Text("Reopen, re-export and review every comparison you saved.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()

            SearchFieldView(text: $searchText, placeholder: "Search saved comparisons…")
                .frame(width: 230)

            Picker("Sort", selection: $sortOption) {
                ForEach(SortOption.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .frame(width: 170)
            .platformHelp("Sort saved comparisons")
        }
    }

    // MARK: - Filtering

    private struct FilteredRecordSnapshot {
        let records: [SavedComparisonRecord]
        let isEmpty: Bool
    }

    private var filteredRecordSnapshot: FilteredRecordSnapshot {
        let filtered: [SavedComparisonRecord]
        if searchText.isEmpty {
            filtered = records
        } else {
            filtered = records.filter { record in
                record.playerAName.matchesSearch(searchText)
                    || record.playerBName.matchesSearch(searchText)
            }
        }
        let sorted: [SavedComparisonRecord]
        switch sortOption {
        case .newest:
            sorted = filtered.sorted { $0.comparisonDate > $1.comparisonDate }
        case .oldest:
            sorted = filtered.sorted { $0.comparisonDate < $1.comparisonDate }
        case .largestDifference:
            sorted = filtered.sorted { abs($0.scoreDifferenceA) > abs($1.scoreDifferenceA) }
        case .playerName:
            sorted = filtered.sorted { $0.playerAName.localizedCaseInsensitiveCompare($1.playerAName) == .orderedAscending }
        }
        return FilteredRecordSnapshot(records: sorted, isEmpty: sorted.isEmpty)
    }

    // MARK: - Card

    private func savedComparisonCard(_ record: SavedComparisonRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(record.playerAName) vs \(record.playerBName)")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)
                Spacer()
                winnerBadge(record)
            }

            Text("Saved \(record.comparisonDate.mediumFormatted)")
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)

            HStack(spacing: 8) {
                Button("Open Details") {
                    selectedRecord = record
                }
                .buttonStyle(.bordered)

                Button {
                    export(record, asCSV: true)
                } label: {
                    Label("CSV", systemImage: "tablecells")
                }
                .buttonStyle(.bordered)
                .platformHelp("Export as CSV (Pro)")

                Button {
                    export(record, asCSV: false)
                } label: {
                    Label("Report", systemImage: "doc.text")
                }
                .buttonStyle(.bordered)
                .platformHelp("Export as plain text (Pro)")

                Spacer()

                Button(role: .destructive) {
                    pendingDelete = record
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.bordered)
                .platformHelp("Delete comparison")
                .accessibilityLabel("Delete comparison")
            }
        }
        .padding(14)
        .cardSurface(cornerRadius: 14)
        .contextMenu {
            Button("Open Details") { selectedRecord = record }
            Divider()
            Button("Export CSV…") { export(record, asCSV: true) }
            Button("Export Report…") { export(record, asCSV: false) }
            Divider()
            Button(role: .destructive) { pendingDelete = record } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func winnerBadge(_ record: SavedComparisonRecord) -> some View {
        let winner = ComparisonWinner(rawValue: record.winnerRaw) ?? .even
        return Text(winner.title)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(winnerColor(winner).opacity(0.15)))
            .foregroundStyle(winnerColor(winner))
    }

    private func winnerColor(_ winner: ComparisonWinner) -> Color {
        switch winner {
        case .playerA: AppTheme.accentBlue
        case .playerB: AppTheme.accentGold
        case .even: AppTheme.accentGreen
        }
    }

    // MARK: - Export

    private func export(_ record: SavedComparisonRecord, asCSV: Bool) {
        guard container.subscriptionManager.isPremium else {
            container.appState.isShowingPaywall = true
            return
        }
        guard let result = record.decodedResult else {
            container.appState.showBanner("This comparison could not be decoded.")
            return
        }
        if asCSV {
            exportDocument = ExportDocument(content: ExportService.comparisonCSV(result))
            isExportingCSV = true
        } else {
            exportDocument = ExportDocument(content: ExportService.comparisonTextReport(result))
            isExportingReport = true
        }
    }
}

/// Detail sheet for one saved comparison.
struct SavedComparisonDetailView: View {

    let record: SavedComparisonRecord

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if let result = record.decodedResult {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(result.playerA.displayName) vs \(result.playerB.displayName)")
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(AppTheme.primaryText)
                                Text("Saved \(result.date.mediumFormatted)")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                            Spacer()
                            Button("Close") { dismiss() }
                        }

                        ComparisonWinnerView(result: result)
                        ComparisonChartView(result: result)
                        ComparisonStatsTable(result: result)
                    }
                    .padding(24)
                }
            } else {
                EmptyStateView(
                    icon: "exclamationmark.triangle",
                    title: "Could not open comparison",
                    message: "The stored snapshot could not be decoded."
                )
            }
        }
        .frame(minWidth: 760, minHeight: 640)
        .background(AppTheme.appBackground)
    }
}