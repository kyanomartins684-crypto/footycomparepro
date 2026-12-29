//
//  SquadBuilderView.swift
//  FootyComparePro
//

import SwiftUI

/// The squad builder workspace: squad management, pitch, stats panel.
struct SquadBuilderView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var viewModel = container.squadBuilderViewModel

        HStack(alignment: .top, spacing: 20) {
            squadListPanel
            pitchPanel
            statsPanel
        }
        .padding(24)
        .sheet(isPresented: $viewModel.isPickerPresented) {
            SquadPlayerPickerSheet()
        }
        .confirmationDialog(
            "Delete this squad?",
            isPresented: Binding(
                get: { viewModel.pendingDeleteSquad != nil },
                set: { if !$0 { viewModel.pendingDeleteSquad = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let squad = viewModel.pendingDeleteSquad {
                    viewModel.deleteSquad(squad)
                }
            }
            Button("Cancel", role: .cancel) {
                viewModel.pendingDeleteSquad = nil
            }
        } message: {
            Text("The squad and its lineup will be removed permanently.")
        }
    }

    // MARK: - Squad list

    private var squadListPanel: some View {
        @Bindable var viewModel = container.squadBuilderViewModel

        return VStack(alignment: .leading, spacing: 10) {
            Text("My Squads")
                .sectionTitleStyle()

            Button {
                viewModel.createNewSquad()
            } label: {
                Label("New Squad", systemImage: "plus.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.accentBlue)
            .platformHelp("Free users can keep one squad; Pro users get unlimited")

            if viewModel.squads.isEmpty {
                Text("No saved squads yet.")
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.vertical, 6)
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(viewModel.squads) { squad in
                            squadRow(squad)
                        }
                    }
                }
            }
        }
        .padding(14)
        .frame(width: 230, alignment: .topLeading)
        .cardSurface(cornerRadius: 16)
    }

    private func squadRow(_ squad: SquadRecord) -> some View {
        @Bindable var viewModel = container.squadBuilderViewModel

        return Button {
            viewModel.loadSquad(squad)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(squad.name)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(
                            squad.id == viewModel.currentSquadID
                                ? AppTheme.accentBlue
                                : AppTheme.primaryText
                        )
                        .lineLimit(1)
                    Spacer()
                    Text(squad.formationRaw)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Text("\(squad.assignments.count) players · updated \(squad.updatedAt.shortFormatted)")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(squad.id == viewModel.currentSquadID
                          ? AppTheme.accentBlue.opacity(0.12)
                          : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                viewModel.loadSquad(squad)
            } label: {
                Label("Load", systemImage: "arrow.down.circle")
            }
            Button {
                viewModel.loadSquad(squad)
                viewModel.duplicateCurrentSquad()
            } label: {
                Label("Duplicate", systemImage: "plus.square.on.square")
            }
            Divider()
            Button(role: .destructive) {
                viewModel.pendingDeleteSquad = squad
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    // MARK: - Pitch

    private var pitchPanel: some View {
        @Bindable var viewModel = container.squadBuilderViewModel

        return VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        TextField("Squad Name", text: $viewModel.currentSquadName)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 200)
                        Text("\(viewModel.assignedPlayers.count) of \(viewModel.slots.count) slots filled")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    Spacer()
                    Button("Save") {
                        viewModel.saveCurrentSquad()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.accentGreen)
                    .platformHelp("Save this squad (⌘S)"
                    )
                    .keyboardShortcut("s", modifiers: .command)
                }
                FormationPickerView(selection: $viewModel.currentFormation)
            }

            PitchView(
                slots: viewModel.slots,
                playerProvider: { slotID in viewModel.player(forSlot: slotID) },
                selectedSlotID: viewModel.selectedSlotID,
                onSelectSlot: { slot in
                    viewModel.selectedSlotID = slot.id
                    viewModel.isPickerPresented = true
                },
                onRemovePlayer: { slot in
                    viewModel.removePlayer(from: slot)
                },
                onDropPlayer: { playerID, slot in
                    guard let player = container.playerRepository.player(id: playerID) else { return }
                    viewModel.assignPlayer(player, to: slot)
                }
            )
            .frame(maxWidth: 430, maxHeight: 640)
            .clipped()

            HStack {
                Button {
                    viewModel.clearSquad()
                } label: {
                    Label("Clear Lineup", systemImage: "trash")
                }
                .buttonStyle(.bordered)

                Button {
                    viewModel.exportSquadSummary()
                } label: {
                    Label("Export Summary", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.bordered)
                .platformHelp("Export squad summary as text (Pro)")
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .cardSurface(cornerRadius: 16)
        .clipped()
    }

    // MARK: - Stats

    private var statsPanel: some View {
        @Bindable var viewModel = container.squadBuilderViewModel

        let stats = viewModel.stats
        let warnings = viewModel.positionWarnings

        return VStack(alignment: .leading, spacing: 12) {
            Text("Squad Analysis")
                .sectionTitleStyle()

            statRow(title: "Average Overall", value: stats.playerCount == 0 ? "—" : stats.averageOverall.oneDecimalString, color: AppTheme.accentBlue)
            statRow(title: "Attack", value: stats.attackScore == 0 ? "—" : stats.attackScore.oneDecimalString, color: AppTheme.accentGreen)
            statRow(title: "Midfield", value: stats.midfieldScore == 0 ? "—" : stats.midfieldScore.oneDecimalString, color: AppTheme.accentGold)
            statRow(title: "Defense", value: stats.defenseScore == 0 ? "—" : stats.defenseScore.oneDecimalString, color: AppTheme.accentOrange)
            statRow(title: "Chemistry", value: "\(stats.chemistry)", color: chemistryColor(stats.chemistry))

            Divider()

            Text("Players")
                .font(.callout.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryText)

                        if viewModel.assignedPlayers.isEmpty {
                Text("No players assigned yet. Click a slot to choose a player, or drag a card from Favorites onto the pitch.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(viewModel.assignedPlayers) { player in
                            BoundedRow {
                                Text(player.positionAbbreviation)
                                    .font(.caption2.weight(.bold))
                                    .frame(width: 26)
                                    .foregroundStyle(Color(hex: player.clubColorHex))
                                Text(player.displayName)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.primaryText)
                                    .lineLimit(1)
                                Spacer()
                                Text("\(player.overallRating)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AppTheme.color(for: player.overallRating))
                            }
                        }
                    }
                    .frame(maxHeight: 260)
                }
            }

            if !warnings.isEmpty {
                Divider()
                Text("Warnings")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(AppTheme.accentOrange)
                ForEach(warnings, id: \.self) { warning in
                    Label(warning, systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(AppTheme.accentOrange)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(14)
        .frame(width: 260, alignment: .topLeading)
        .cardSurface(cornerRadius: 16)
    }

    private func statRow(title: String, value: String, color: Color) -> some View {
        HStack {
            Text(title)
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)
            Spacer()
            Text(value)
                .font(.callout.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(color)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title)")
        .accessibilityValue(value)
    }

    private func chemistryColor(_ value: Int) -> Color {
        switch value {
        case 80...100: AppTheme.accentGreen
        case 60..<80: AppTheme.accentGold
        default: AppTheme.accentOrange
        }
    }
}

/// Player picker sheet used when a slot is selected.
struct SquadPlayerPickerSheet: View {

    @Environment(AppContainer.self) private var container
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""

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
                .accessibilityLabel("Close picker")
            }

            SearchFieldView(text: $searchText, placeholder: "Search players…")

            List(filteredPlayers) { player in
                HStack(spacing: 10) {
                    PlayerAvatarView(player: player, size: 22)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(player.displayName)
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(AppTheme.primaryText)
                            .lineLimit(1)
                        Text("\(player.position.displayName) · \(player.club)")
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
                    guard let slotID = container.squadBuilderViewModel.selectedSlotID,
                          let slot = container.squadBuilderViewModel.slots.first(where: { $0.id == slotID }) else {
                        dismiss()
                        return
                    }
                    container.squadBuilderViewModel.assignPlayer(player, to: slot)
                    dismiss()
                }
                .draggable(player.id)
            }
            .listStyle(.inset)
        }
        .padding(16)
        .frame(width: 480, height: 540)
    }

    private var filteredPlayers: [Player] {
        let players = container.playerRepository.combinedPlayers()
        guard !searchText.isEmpty else { return players }
        return players.filter { $0.matchesSearch(searchText) }
    }
}