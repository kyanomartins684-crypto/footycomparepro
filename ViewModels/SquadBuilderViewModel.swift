//
//  SquadBuilderViewModel.swift
//  FootyComparePro
//

import Foundation
import Observation
import SwiftData

// MARK: - Formation

/// Squad slot role, used to compute attack/midfield/defense scores.
enum SquadRole: Hashable, Sendable {
    case goalkeeper
    case defense
    case midfield
    case attack
}

/// A single position on the pitch. Coordinates are relative (0...1) and are
/// mapped onto the pitch drawing.
struct SquadSlot: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let role: SquadRole
    let acceptedPositions: [PlayerPosition]
    let x: Double
    let y: Double
}

/// The five available formations.
enum Formation: String, CaseIterable, Identifiable, Hashable, Sendable {
    case f433 = "4-3-3"
    case f4231 = "4-2-3-1"
    case f442 = "4-4-2"
    case f352 = "3-5-2"
    case f4312 = "4-3-1-2"

    var id: String { rawValue }

    var slots: [SquadSlot] {
        switch self {
        case .f433:
            [
                SquadSlot(id: "GK", title: "GK", role: .goalkeeper, acceptedPositions: [.goalkeeper], x: 0.5, y: 0.92),
                SquadSlot(id: "RB", title: "RB", role: .defense, acceptedPositions: [.rightBack, .leftBack, .centreBack], x: 0.10, y: 0.76),
                SquadSlot(id: "CB1", title: "CB", role: .defense, acceptedPositions: [.centreBack, .rightBack, .leftBack], x: 0.36, y: 0.78),
                SquadSlot(id: "CB2", title: "CB", role: .defense, acceptedPositions: [.centreBack, .rightBack, .leftBack], x: 0.64, y: 0.78),
                SquadSlot(id: "LB", title: "LB", role: .defense, acceptedPositions: [.leftBack, .rightBack, .centreBack], x: 0.90, y: 0.76),
                SquadSlot(id: "DM", title: "DM", role: .midfield, acceptedPositions: [.defensiveMidfielder, .centralMidfielder], x: 0.5, y: 0.60),
                SquadSlot(id: "CM1", title: "CM", role: .midfield, acceptedPositions: [.centralMidfielder, .defensiveMidfielder, .attackingMidfielder], x: 0.26, y: 0.44),
                SquadSlot(id: "CM2", title: "CM", role: .midfield, acceptedPositions: [.centralMidfielder, .defensiveMidfielder, .attackingMidfielder], x: 0.74, y: 0.44),
                SquadSlot(id: "RW", title: "RW", role: .attack, acceptedPositions: [.rightWinger, .attackingMidfielder], x: 0.10, y: 0.22),
                SquadSlot(id: "ST", title: "ST", role: .attack, acceptedPositions: [.striker, .attackingMidfielder], x: 0.5, y: 0.14),
                SquadSlot(id: "LW", title: "LW", role: .attack, acceptedPositions: [.leftWinger, .attackingMidfielder], x: 0.90, y: 0.22)
            ]
        case .f4231:
            [
                SquadSlot(id: "GK", title: "GK", role: .goalkeeper, acceptedPositions: [.goalkeeper], x: 0.5, y: 0.92),
                SquadSlot(id: "RB", title: "RB", role: .defense, acceptedPositions: [.rightBack, .leftBack, .centreBack], x: 0.10, y: 0.76),
                SquadSlot(id: "CB1", title: "CB", role: .defense, acceptedPositions: [.centreBack, .rightBack, .leftBack], x: 0.36, y: 0.78),
                SquadSlot(id: "CB2", title: "CB", role: .defense, acceptedPositions: [.centreBack, .rightBack, .leftBack], x: 0.64, y: 0.78),
                SquadSlot(id: "LB", title: "LB", role: .defense, acceptedPositions: [.leftBack, .rightBack, .centreBack], x: 0.90, y: 0.76),
                SquadSlot(id: "DM1", title: "DM", role: .midfield, acceptedPositions: [.defensiveMidfielder, .centralMidfielder], x: 0.30, y: 0.60),
                SquadSlot(id: "DM2", title: "DM", role: .midfield, acceptedPositions: [.defensiveMidfielder, .centralMidfielder], x: 0.70, y: 0.60),
                SquadSlot(id: "RW", title: "RW", role: .attack, acceptedPositions: [.rightWinger, .attackingMidfielder], x: 0.10, y: 0.36),
                SquadSlot(id: "AM", title: "AM", role: .attack, acceptedPositions: [.attackingMidfielder, .centralMidfielder], x: 0.5, y: 0.38),
                SquadSlot(id: "LW", title: "LW", role: .attack, acceptedPositions: [.leftWinger, .attackingMidfielder], x: 0.90, y: 0.36),
                SquadSlot(id: "ST", title: "ST", role: .attack, acceptedPositions: [.striker, .attackingMidfielder], x: 0.5, y: 0.14)
            ]
        case .f442:
            [
                SquadSlot(id: "GK", title: "GK", role: .goalkeeper, acceptedPositions: [.goalkeeper], x: 0.5, y: 0.92),
                SquadSlot(id: "RB", title: "RB", role: .defense, acceptedPositions: [.rightBack, .leftBack, .centreBack], x: 0.10, y: 0.76),
                SquadSlot(id: "CB1", title: "CB", role: .defense, acceptedPositions: [.centreBack, .rightBack, .leftBack], x: 0.36, y: 0.78),
                SquadSlot(id: "CB2", title: "CB", role: .defense, acceptedPositions: [.centreBack, .rightBack, .leftBack], x: 0.64, y: 0.78),
                SquadSlot(id: "LB", title: "LB", role: .defense, acceptedPositions: [.leftBack, .rightBack, .centreBack], x: 0.90, y: 0.76),
                SquadSlot(id: "CM1", title: "CM", role: .midfield, acceptedPositions: [.centralMidfielder, .defensiveMidfielder, .attackingMidfielder], x: 0.26, y: 0.54),
                SquadSlot(id: "CM2", title: "CM", role: .midfield, acceptedPositions: [.centralMidfielder, .defensiveMidfielder, .attackingMidfielder], x: 0.74, y: 0.54),
                SquadSlot(id: "RW", title: "RM", role: .midfield, acceptedPositions: [.rightWinger, .centralMidfielder, .attackingMidfielder], x: 0.10, y: 0.38),
                SquadSlot(id: "LW", title: "LM", role: .midfield, acceptedPositions: [.leftWinger, .centralMidfielder, .attackingMidfielder], x: 0.90, y: 0.38),
                SquadSlot(id: "ST1", title: "ST", role: .attack, acceptedPositions: [.striker, .attackingMidfielder], x: 0.36, y: 0.16),
                SquadSlot(id: "ST2", title: "ST", role: .attack, acceptedPositions: [.striker, .attackingMidfielder], x: 0.64, y: 0.16)
            ]
        case .f352:
            [
                SquadSlot(id: "GK", title: "GK", role: .goalkeeper, acceptedPositions: [.goalkeeper], x: 0.5, y: 0.92),
                SquadSlot(id: "CB1", title: "CB", role: .defense, acceptedPositions: [.centreBack], x: 0.16, y: 0.74),
                SquadSlot(id: "CB2", title: "CB", role: .defense, acceptedPositions: [.centreBack], x: 0.5, y: 0.76),
                SquadSlot(id: "CB3", title: "CB", role: .defense, acceptedPositions: [.centreBack], x: 0.84, y: 0.74),
                SquadSlot(id: "RWB", title: "RWB", role: .midfield, acceptedPositions: [.rightBack, .rightWinger], x: 0.08, y: 0.50),
                SquadSlot(id: "CM1", title: "CM", role: .midfield, acceptedPositions: [.centralMidfielder, .defensiveMidfielder], x: 0.30, y: 0.56),
                SquadSlot(id: "CM2", title: "CM", role: .midfield, acceptedPositions: [.centralMidfielder, .defensiveMidfielder, .attackingMidfielder], x: 0.5, y: 0.52),
                SquadSlot(id: "CM3", title: "CM", role: .midfield, acceptedPositions: [.centralMidfielder, .defensiveMidfielder], x: 0.70, y: 0.56),
                SquadSlot(id: "LWB", title: "LWB", role: .midfield, acceptedPositions: [.leftBack, .leftWinger], x: 0.92, y: 0.50),
                SquadSlot(id: "ST1", title: "ST", role: .attack, acceptedPositions: [.striker, .attackingMidfielder], x: 0.36, y: 0.16),
                SquadSlot(id: "ST2", title: "ST", role: .attack, acceptedPositions: [.striker, .attackingMidfielder], x: 0.64, y: 0.16)
            ]
        case .f4312:
            [
                SquadSlot(id: "GK", title: "GK", role: .goalkeeper, acceptedPositions: [.goalkeeper], x: 0.5, y: 0.92),
                SquadSlot(id: "RB", title: "RB", role: .defense, acceptedPositions: [.rightBack, .leftBack, .centreBack], x: 0.10, y: 0.76),
                SquadSlot(id: "CB1", title: "CB", role: .defense, acceptedPositions: [.centreBack, .rightBack, .leftBack], x: 0.36, y: 0.78),
                SquadSlot(id: "CB2", title: "CB", role: .defense, acceptedPositions: [.centreBack, .rightBack, .leftBack], x: 0.64, y: 0.78),
                SquadSlot(id: "LB", title: "LB", role: .defense, acceptedPositions: [.leftBack, .rightBack, .centreBack], x: 0.90, y: 0.76),
                SquadSlot(id: "CM1", title: "CM", role: .midfield, acceptedPositions: [.centralMidfielder, .defensiveMidfielder], x: 0.20, y: 0.56),
                SquadSlot(id: "CM2", title: "CM", role: .midfield, acceptedPositions: [.centralMidfielder, .defensiveMidfielder], x: 0.5, y: 0.58),
                SquadSlot(id: "CM3", title: "CM", role: .midfield, acceptedPositions: [.centralMidfielder, .defensiveMidfielder], x: 0.80, y: 0.56),
                SquadSlot(id: "AM", title: "AM", role: .attack, acceptedPositions: [.attackingMidfielder, .centralMidfielder], x: 0.5, y: 0.36),
                SquadSlot(id: "ST1", title: "ST", role: .attack, acceptedPositions: [.striker, .attackingMidfielder], x: 0.36, y: 0.14),
                SquadSlot(id: "ST2", title: "ST", role: .attack, acceptedPositions: [.striker, .attackingMidfielder], x: 0.64, y: 0.14)
            ]
        }
    }
}

// MARK: - Squad stats

/// Computed scores for the current squad.
struct SquadStats: Hashable {
    let playerCount: Int
    let averageOverall: Double
    let attackScore: Double
    let midfieldScore: Double
    let defenseScore: Double
    let chemistry: Int
}

// MARK: - View model

/// Drives the Squad Builder: formations, assignments, stats, persistence.
@MainActor
@Observable
final class SquadBuilderViewModel {

    private let container: AppContainer

    // MARK: - State

    private(set) var squads: [SquadRecord] = []
    var currentSquadID: UUID?
    var currentSquadName = "My Dream XI"
    var currentFormation: Formation = .f433
    private(set) var assignments: [String: String] = [:]
    var selectedSlotID: String?
    var isPickerPresented = false
    var pendingDeleteSquad: SquadRecord?

    // MARK: - Init

    init(container: AppContainer) {
        self.container = container
        refreshSquads()
    }

    // MARK: - Squad list

    func refreshSquads() {
        let descriptor = FetchDescriptor<SquadRecord>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        squads = (try? container.modelContext.fetch(descriptor)) ?? []
        if squads.isEmpty {
            currentSquadID = nil
            assignments = [:]
            currentSquadName = "My Dream XI"
        } else if currentSquadID == nil {
            loadSquad(squads[0])
        }
    }

    func createNewSquad() {
        if !container.subscriptionManager.isPremium && squads.count >= Constants.freeSquadLimit {
            container.appState.isShowingPaywall = true
            return
        }
        currentSquadID = nil
        currentSquadName = "My Dream XI"
        assignments = [:]
        selectedSlotID = nil
    }

    func loadSquad(_ record: SquadRecord) {
        currentSquadID = record.id
        currentSquadName = record.name
        currentFormation = Formation(rawValue: record.formationRaw) ?? .f433
        assignments = record.assignments
    }

    func saveCurrentSquad() {
        let trimmedName = currentSquadName.trimmingCharacters(in: .whitespaces)
        let name = trimmedName.isEmpty ? "My Dream XI" : trimmedName
        currentSquadName = name

        if let currentSquadID,
           let existing = squads.first(where: { $0.id == currentSquadID }) {
            existing.name = name
            existing.formationRaw = currentFormation.rawValue
            existing.assignmentsJSON = SquadRecord.encode(assignments: assignments)
            existing.updatedAt = Date()
        } else {
            if !container.subscriptionManager.isPremium && squads.count >= Constants.freeSquadLimit {
                container.appState.isShowingPaywall = true
                return
            }
            let record = SquadRecord(
                name: name,
                formationRaw: currentFormation.rawValue,
                assignmentsJSON: SquadRecord.encode(assignments: assignments)
            )
            container.modelContext.insert(record)
            currentSquadID = record.id
        }
        do {
            try container.modelContext.save()
            container.appState.showBanner("Squad “\(name)” saved.")
        } catch {
            container.appState.showBanner("Could not save squad: \(error.localizedDescription)")
        }
        refreshSquads()
    }

    func duplicateCurrentSquad() {
        let copy = SquadRecord(
            name: "\(currentSquadName) Copy",
            formationRaw: currentFormation.rawValue,
            assignmentsJSON: SquadRecord.encode(assignments: assignments)
        )
        container.modelContext.insert(copy)
        try? container.modelContext.save()
        loadSquad(copy)
        refreshSquads()
    }

    func deleteSquad(_ record: SquadRecord) {
        container.modelContext.delete(record)
        try? container.modelContext.save()
        if currentSquadID == record.id {
            currentSquadID = nil
            refreshSquads()
        } else {
            refreshSquads()
        }
    }

    func deleteAllSquads() {
        for record in squads {
            container.modelContext.delete(record)
        }
        try? container.modelContext.save()
        currentSquadID = nil
        assignments = [:]
        refreshSquads()
    }

    // MARK: - Assignments

    var slots: [SquadSlot] { currentFormation.slots }

    func player(forSlot slotID: String) -> Player? {
        guard let playerID = assignments[slotID] else { return nil }
        return container.playerRepository.player(id: playerID)
    }

    private var assignedPlayersCache: [Player]?

    var assignedPlayers: [Player] {
        if let cached = assignedPlayersCache { return cached }
        let result = slots.compactMap { player(forSlot: $0.id) }
        assignedPlayersCache = result
        return result
    }

    func invalidateAssignedPlayersCache() {
        assignedPlayersCache = nil
    }

    func assignPlayer(_ player: Player, to slot: SquadSlot) {
        // A player can only occupy one slot at a time.
        if let existingSlot = assignments.first(where: { $0.value == player.id }) {
            assignments.removeValue(forKey: existingSlot.key)
        }
        assignments[slot.id] = player.id
    }

    func removePlayer(from slot: SquadSlot) {
        assignments.removeValue(forKey: slot.id)
    }

    func clearSquad() {
        assignments = [:]
    }

    /// Places a player into the first empty slot that accepts their position.
    /// Falls back to the first empty slot (with a warning) when needed.
    @discardableResult
    func addPlayerAutomatically(_ playerID: String) -> Bool {
        guard let player = container.playerRepository.player(id: playerID) else { return false }
        if assignments.values.contains(playerID) {
            return true
        }
        if let naturalSlot = slots.first(where: { slot in
            assignments[slot.id] == nil && slot.acceptedPositions.contains(player.position)
        }) {
            assignPlayer(player, to: naturalSlot)
            return true
        }
        if let emptySlot = slots.first(where: { assignments[$0.id] == nil }) {
            assignPlayer(player, to: emptySlot)
            return true
        }
        return false
    }

    // MARK: - Warnings

    /// Players placed outside their natural positions.
    var positionWarnings: [String] {
        var warnings: [String] = []
        for slot in slots {
            guard let playerID = assignments[slot.id],
                  let player = container.playerRepository.player(id: playerID),
                  !slot.acceptedPositions.contains(player.position) else {
                continue
            }
            warnings.append("\(player.displayName) is playing out of position at \(slot.title).")
        }
        return warnings
    }

    // MARK: - Stats

    var stats: SquadStats {
        let players = assignedPlayers
        guard !players.isEmpty else {
            return SquadStats(playerCount: 0, averageOverall: 0, attackScore: 0, midfieldScore: 0, defenseScore: 0, chemistry: 50)
        }

        let average = Double(players.map(\.overallRating).reduce(0, +)) / Double(players.count)

        func averageForRole(_ role: SquadRole) -> Double {
            let ids = slots.filter { $0.role == role }.compactMap { assignments[$0.id] }
            guard !ids.isEmpty else { return 0 }
            let ratings = ids.compactMap { id in container.playerRepository.player(id: id)?.overallRating }
            guard !ratings.isEmpty else { return 0 }
            return Double(ratings.reduce(0, +)) / Double(ratings.count)
        }

        // Pairwise chemistry: same club +4, same league +2, same nationality +1.
        var weighted = 0.0
        var pairCount = 0
        for i in 0..<players.count {
            for j in (i + 1)..<players.count {
                pairCount += 1
                let a = players[i]
                let b = players[j]
                if a.club == b.club { weighted += 4 }
                if a.league == b.league { weighted += 2 }
                if a.nationality == b.nationality { weighted += 1 }
            }
        }
        let maxWeighted = Double(pairCount) * 7.0
        let chemistry = pairCount == 0 ? 50 : Int((50 + 50 * (weighted / maxWeighted)).rounded())

        return SquadStats(
            playerCount: players.count,
            averageOverall: average,
            attackScore: averageForRole(.attack),
            midfieldScore: averageForRole(.midfield),
            defenseScore: averageForRole(.defense),
            chemistry: min(100, chemistry)
        )
    }

    var formationDisplayName: String { currentFormation.rawValue }

    // MARK: - Export

    func exportSquadSummary() {
        guard container.subscriptionManager.isPremium else {
            container.appState.isShowingPaywall = true
            return
        }
        ExportService.presentSavePanel(
            content: ExportService.squadSummaryText(
                name: currentSquadName,
                formation: currentFormation,
                players: assignedPlayers
            ),
            defaultName: "\(currentSquadName) - Squad.txt",
            isCSV: false
        ) { [container] error in
            container.appState.showBanner(error.localizedDescription)
        }
    }
}