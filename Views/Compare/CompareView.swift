//
//  CompareView.swift
//  FootyComparePro
//

import SwiftUI

/// The head-to-head comparison workspace.
struct CompareView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var viewModel = container.compareViewModel

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                selectionRow

                HonestNoteView(text: "Honest data note: the database has no injury records, real transfer or market values, or head-to-head history, so those items are not shown. Per-90 stats appear only when the data set includes minutes played. Shareable comparison cards use the bundled data set of this app.")

                if let result = viewModel.result {
                    ComparisonWinnerView(result: result)
                    statTiles(result)
                    comparisonRadarCard(result)
                    ComparisonChartView(result: result)
                    ComparisonStatsTable(result: result)
                    Per90Panel(playerA: result.playerA, playerB: result.playerB)
                    explanationCard(result: result)
                    actionRow
                } else {
                    instructions
                    recentlyViewedSection
                }

                watchlistSection
            }
            .padding(24)
        }
        .sheet(isPresented: $viewModel.isPickerPresented) {
            PlayerPickerSheetView()
        }
        .alert("Same player selected", isPresented: $viewModel.duplicateAttempt) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("A player cannot be compared with themselves. Choose a different player.")
        }
        .macOnlyOnExit {
            viewModel.handleEscape()
        }
        .fileExporter(
            isPresented: $viewModel.isExportingCSV,
            document: viewModel.exportDocument,
            contentType: .commaSeparatedText,
            defaultFilename: "\(exportFilename).csv"
        ) { _ in }
        .fileExporter(
            isPresented: $viewModel.isExportingReport,
            document: viewModel.exportDocument,
            contentType: .plainText,
            defaultFilename: "\(exportFilename).txt"
        ) { _ in }
    }

    // MARK: - Header

    private var header: some View {
        let viewModel = container.compareViewModel
        return HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Compare")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                Text("Two players. Every stat. A fair winner.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 8) {
                    if viewModel.isPremium {
                        PremiumBadgeView(compact: true)
                    }
                    Text(viewModel.usageLabel)
                        .font(.callout)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                if !viewModel.isPremium {
                    Button("Unlock Unlimited") {
                        container.appState.isShowingPaywall = true
                    }
                    .platformLinkButtonStyle()
                    .font(.callout)
                }
            }
        }
    }

    // MARK: - Selection

    private var selectionRow: some View {
        let viewModel = container.compareViewModel
        return HStack(spacing: 12) {
            PlayerSelectionPanel(
                slot: .a,
                player: viewModel.playerA,
                onChoose: { viewModel.choosePlayer(for: .a) },
                onRemove: { viewModel.removePlayer(from: .a) }
            )

            Button {
                viewModel.swapPlayers()
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.title2)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.bordered)
            .platformHelp("Swap Player A and Player B")
            .accessibilityLabel("Swap players")

            PlayerSelectionPanel(
                slot: .b,
                player: viewModel.playerB,
                onChoose: { viewModel.choosePlayer(for: .b) },
                onRemove: { viewModel.removePlayer(from: .b) }
            )
        }
        .frame(minHeight: 150)
    }

    // MARK: - Instructions

    private var instructions: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("How it works")
                .sectionTitleStyle()
            Text("Pick one player for each slot using the Choose buttons, drag a player card from the database into a slot, or click a recently viewed player. As soon as both slots are filled, the comparison runs automatically.")
                .secondaryLabelStyle()
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .cardSurface(cornerRadius: 14)
    }

    // MARK: - Watchlist

    @ViewBuilder
    private var watchlistSection: some View {
        let viewModel = container.compareViewModel
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderView(
                title: "Watchlist",
                subtitle: "Players you want to keep an eye on. Saved between launches."
            )
            if viewModel.watchlistPlayers.isEmpty {
                Text("Your watchlist is empty. Add players from the player picker or from Home.")
                    .secondaryLabelStyle()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.watchlistPlayers) { player in
                            HStack(spacing: 10) {
                                PlayerAvatarView(player: player, size: 24)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(player.displayName)
                                        .font(.callout.weight(.semibold))
                                        .foregroundStyle(AppTheme.primaryText)
                                        .lineLimit(1)
                                    Text("\(player.positionAbbreviation) · \(player.club)")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryText)
                                        .lineLimit(1)
                                }
                                RatingBadgeView(rating: player.overallRating, size: .small)
                                Button("Compare") {
                                    viewModel.preset(playerID: player.id)
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                                Button {
                                    viewModel.toggleWatchlist(player)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                                .buttonStyle(.plain)
                                .platformHelp("Remove from watchlist")
                            }
                            .padding(10)
                            .cardSurface(cornerRadius: 12)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Recently viewed

    @ViewBuilder
    private var recentlyViewedSection: some View {
        let viewModel = container.compareViewModel
        if !viewModel.recentPlayers.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeaderView(
                    title: "Recently Viewed",
                    subtitle: "Click a player to fill an empty slot."
                )
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.recentPlayers) { player in
                            Button {
                                viewModel.preset(playerID: player.id)
                            } label: {
                                HStack(spacing: 10) {
                                    PlayerAvatarView(player: player, size: 24)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(player.displayName)
                                            .font(.callout.weight(.semibold))
                                            .foregroundStyle(AppTheme.primaryText)
                                        Text("\(player.positionAbbreviation) · \(player.club)")
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.secondaryText)
                                    }
                                    RatingBadgeView(rating: player.overallRating, size: .small)
                                }
                                .padding(10)
                                .cardSurface(cornerRadius: 12)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    // MARK: - FM style stat tiles and radar

    private func statTiles(_ result: ComparisonResult) -> some View {
        let a = result.playerA
        let b = result.playerB
        return HStack(spacing: 12) {
            FMStatTile(
                title: "Overall",
                textA: "\(a.overallRating)",
                textB: "\(b.overallRating)",
                valueA: Double(a.overallRating),
                valueB: Double(b.overallRating)
            )
            FMStatTile(
                title: "Potential",
                textA: "\(a.potentialRating)",
                textB: "\(b.potentialRating)",
                valueA: Double(a.potentialRating),
                valueB: Double(b.potentialRating)
            )
            FMStatTile(
                title: "Average Attribute",
                textA: String(format: "%.1f", a.averageOutfieldAttribute),
                textB: String(format: "%.1f", b.averageOutfieldAttribute),
                valueA: a.averageOutfieldAttribute,
                valueB: b.averageOutfieldAttribute
            )
            FMStatTile(
                title: "Best Attribute",
                textA: bestAttribute(a),
                textB: bestAttribute(b),
                valueA: Double(maxAttribute(a)),
                valueB: Double(maxAttribute(b))
            )
        }
    }

    private func bestAttribute(_ player: Player) -> String {
        let best = player.primaryAttributes.max { $0.value < $1.value }
        return "\(best?.key.displayName ?? "-") \((best?.value ?? 0))"
    }

    private func maxAttribute(_ player: Player) -> Int {
        player.primaryAttributes.map(\.value).max() ?? 0
    }

    private func comparisonRadarCard(_ result: ComparisonResult) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderView(
                title: "Head-to-Head Radar",
                subtitle: "Both players on one chart. The larger shape leads."
            )
            RadarChartView(
                axisLabels: result.playerA.primaryAttributes.map { $0.key.displayName },
                series: [
                    RadarSeries(
                        id: "a",
                        label: result.playerA.displayName,
                        color: AppTheme.accentBlue,
                        values: result.playerA.primaryAttributes.map { Double($0.value) / 99.0 }
                    ),
                    RadarSeries(
                        id: "b",
                        label: result.playerB.displayName,
                        color: AppTheme.accentGold,
                        values: result.playerB.primaryAttributes.map { Double($0.value) / 99.0 }
                    )
                ],
                height: 300
            )
            .padding(14)
            .cardSurface(cornerRadius: 14)
        }
    }

    // MARK: - Explanation

    private func explanationCard(result: ComparisonResult) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("How the winner was calculated", systemImage: "function")
                .font(.callout.weight(.semibold))
                .foregroundStyle(AppTheme.primaryText)
            Text(result.algorithmDescription)
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .cardSurface(cornerRadius: 14)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Actions

    private var actionRow: some View {
        let viewModel = container.compareViewModel
        return HStack(spacing: 10) {
            Button {
                viewModel.saveCurrentComparison()
            } label: {
                Label("Save Comparison", systemImage: "square.and.arrow.down")
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])
            .platformHelp("Save comparison (⌘⇧S)")
            .disabled(!viewModel.canSaveComparison)

            Button {
                viewModel.prepareExportCSV()
            } label: {
                Label(viewModel.isPremium ? "Export CSV" : "Export CSV · Pro",
                      systemImage: viewModel.isPremium ? "tablecells" : "lock.fill")
            }
            .platformHelp("Export comparison as CSV (Pro)")

            Button {
                viewModel.prepareExportReport()
            } label: {
                Label(viewModel.isPremium ? "Export Report" : "Export Report · Pro",
                      systemImage: viewModel.isPremium ? "doc.text" : "lock.fill")
            }
            .platformHelp("Export plain-text report (Pro)")

            Button {
                viewModel.exportShareCardPNG()
            } label: {
                Label("Share Card (PNG)", systemImage: "photo.on.rectangle")
            }
            .platformHelp("Save a shareable comparison card as a PNG image")

            Spacer()

            Button(role: .destructive) {
                viewModel.resetComparison()
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
            }
        }
    }

    private var exportedFilenameBase: String {
        let viewModel = container.compareViewModel
        let a = viewModel.playerA?.displayName.replacingOccurrences(of: " ", with: "-") ?? "A"
        let b = viewModel.playerB?.displayName.replacingOccurrences(of: " ", with: "-") ?? "B"
        return "\(a)-vs-\(b)"
    }

    private var exportFilename: String {
        "\(exportedFilenameBase)-\(UUID().uuidString.prefix(8))"
    }
}

/// Searchable player picker sheet used to fill comparison slots.
struct PlayerPickerSheetView: View {

    @Environment(AppContainer.self) private var container
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""
    @State private var positionFilter: PlayerPosition?
    @State private var leagueFilter: String?

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Choose a Player")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .buttonStyle(.plain)
                .platformHelp("Close")
                .accessibilityLabel("Close player picker")
            }

            SearchFieldView(text: $searchText, placeholder: "Search players…")

            HStack(spacing: 10) {
                Picker("Position", selection: $positionFilter) {
                    Text("All positions").tag(PlayerPosition?.none)
                    ForEach(PlayerPosition.allCases) { pos in
                        Text(pos.displayName).tag(PlayerPosition?.some(pos))
                    }
                }
                .frame(maxWidth: 200)
                Picker("League", selection: $leagueFilter) {
                    Text("All leagues").tag(String?.none)
                    ForEach(availableLeagues, id: \.self) { league in
                        Text(league).tag(String?.some(league))
                    }
                }
                .frame(maxWidth: 220)
            }

            List(filteredPlayers) { player in
                HStack(spacing: 10) {
                    Image(systemName: player.profileSymbolName)
                        .foregroundStyle(Color(hex: player.clubColorHex))
                        .frame(width: 24)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(player.displayName)
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(AppTheme.primaryText)
                            .lineLimit(1)
                        Text("\(player.position.displayName) · \(player.club) · \(player.league)")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)
                    }
                    Spacer()
                    RatingBadgeView(rating: player.overallRating, size: .small)
                }
                .padding(.vertical, 3)
                .contentShape(Rectangle())
                .onTapGesture {
                    container.compareViewModel.selectPlayer(player)
                    dismiss()
                }
                .draggable(player.id)
                .contextMenu {
                    Button {
                        container.compareViewModel.toggleWatchlist(player)
                    } label: {
                        Label("Watchlist", systemImage: "eye")
                    }
                }
            }
            .listStyle(.inset)
        }
        .padding(16)
        .frame(width: 480, height: 560)
    }

    private var availableLeagues: [String] {
        Array(Set(container.compareViewModel.allPlayers.map(\.league))).sorted()
    }

    private var filteredPlayers: [Player] {
        var players = container.compareViewModel.allPlayers
        if let positionFilter {
            players = players.filter { $0.position == positionFilter }
        }
        if let leagueFilter {
            players = players.filter { $0.league == leagueFilter }
        }
        guard !searchText.isEmpty else { return players }
        return players.filter { $0.matchesSearch(searchText) }
    }
}