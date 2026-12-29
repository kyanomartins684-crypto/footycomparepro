//
//  DisplayOptions.swift
//  FootyComparePro
//

import Foundation

/// How the player database is displayed.
enum PlayerViewMode: String, CaseIterable, Identifiable, Hashable, Sendable {
    case grid
    case list

    var id: String { rawValue }

    var title: String {
        switch self {
        case .grid: "Grid"
        case .list: "List"
        }
    }

    var symbolName: String {
        switch self {
        case .grid: "square.grid.2x2"
        case .list: "list.bullet"
        }
    }
}

/// Available ways to order the player database.
enum PlayerSortOption: String, CaseIterable, Identifiable, Hashable, Sendable {
    case overallDescending
    case overallAscending
    case nameAZ
    case nameZA
    case potentialDescending
    case youngest
    case oldest
    case paceDescending
    case shootingDescending
    case passingDescending
    case dribblingDescending
    case defendingDescending
    case physicalDescending

    var id: String { rawValue }

    var title: String {
        switch self {
        case .overallDescending: "Highest Overall"
        case .overallAscending: "Lowest Overall"
        case .nameAZ: "Name A–Z"
        case .nameZA: "Name Z–A"
        case .potentialDescending: "Highest Potential"
        case .youngest: "Youngest"
        case .oldest: "Oldest"
        case .paceDescending: "Highest Pace"
        case .shootingDescending: "Highest Shooting"
        case .passingDescending: "Highest Passing"
        case .dribblingDescending: "Highest Dribbling"
        case .defendingDescending: "Highest Defending"
        case .physicalDescending: "Highest Physical"
        }
    }

    var symbolName: String {
        switch self {
        case .overallDescending: "star.fill"
        case .overallAscending: "star"
        case .nameAZ: "textformat"
        case .nameZA: "textformat.alt"
        case .potentialDescending: "arrow.up.circle.fill"
        case .youngest: "figure.child"
        case .oldest: "hourglass"
        case .paceDescending: "bolt.fill"
        case .shootingDescending: "target"
        case .passingDescending: "arrow.left.arrow.right.circle.fill"
        case .dribblingDescending: "figure.flexibility"
        case .defendingDescending: "shield.fill"
        case .physicalDescending: "dumbbell.fill"
        }
    }

    /// Comparator used when sorting a player list.
    func areInIncreasingOrder(_ a: Player, _ b: Player) -> Bool {
        switch self {
        case .overallDescending: a.overallRating > b.overallRating
        case .overallAscending: a.overallRating < b.overallRating
        case .nameAZ: a.displayName.localizedCaseInsensitiveCompare(b.displayName) == .orderedAscending
        case .nameZA: a.displayName.localizedCaseInsensitiveCompare(b.displayName) == .orderedDescending
        case .potentialDescending: a.potentialRating > b.potentialRating
        case .youngest: a.age < b.age
        case .oldest: a.age > b.age
        case .paceDescending: a.pace > b.pace
        case .shootingDescending: a.shooting > b.shooting
        case .passingDescending: a.passing > b.passing
        case .dribblingDescending: a.dribbling > b.dribbling
        case .defendingDescending: a.defending > b.defending
        case .physicalDescending: a.physical > b.physical
        }
    }
}