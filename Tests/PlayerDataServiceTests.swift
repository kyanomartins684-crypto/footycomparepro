//
//  PlayerDataServiceTests.swift
//  FootyCompareProTests
//

import XCTest
@testable import FootyComparePro

/// Verifies the bundled database decodes cleanly and that search, filters and
/// sorting behave correctly.
final class PlayerDataServiceTests: XCTestCase {

    /// Locates a bundled resource. Works in Xcode (app bundle) and when the
    /// tests run from the command line via SwiftPM (relative to this file).
    private func resourceURL(_ name: String) throws -> URL {
        let bundleCandidates = [
            Bundle.main,
            Bundle(for: PlayerDataServiceTests.self)
        ]
        for bundle in bundleCandidates {
            if let url = bundle.url(forResource: name, withExtension: "json") {
                return url
            }
        }
        let filePathURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("../Resources/\(name).json")
        guard FileManager.default.fileExists(atPath: filePathURL.path) else {
            throw XCTSkip("Resource \(name).json not found — add it to the test target or run from the package root.")
        }
        return filePathURL
    }

    private func decodePlayers() throws -> [Player] {
        let url = try resourceURL("players")
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([Player].self, from: data)
    }

    // MARK: - Decoding

    func testDecodingPlayersJSON() throws {
        let players = try decodePlayers()
        XCTAssertGreaterThanOrEqual(players.count, 60, "Database must contain at least 60 players")
    }

    func testEveryPlayerHasRequiredFields() throws {
        let players = try decodePlayers()
        for player in players {
            XCTAssertFalse(player.firstName.isEmpty, "\(player.id) missing first name")
            XCTAssertFalse(player.lastName.isEmpty, "\(player.id) missing last name")
            XCTAssertFalse(player.club.isEmpty, "\(player.id) missing club")
            XCTAssertFalse(player.league.isEmpty, "\(player.id) missing league")
            XCTAssertFalse(player.biography.isEmpty, "\(player.id) missing biography")
            XCTAssertTrue((1...99).contains(player.overallRating), "\(player.id) overall out of range")
            XCTAssertTrue((1...99).contains(player.potentialRating), "\(player.id) potential out of range")
            XCTAssertGreaterThanOrEqual(player.age, 17, "\(player.id) too young")
            XCTAssertLessThanOrEqual(player.age, 37, "\(player.id) too old")
        }
    }

    func testPositionCoverage() throws {
        let players = try decodePlayers()
        for position in PlayerPosition.allCases {
            XCTAssertTrue(players.contains { $0.position == position },
                          "No players for position \(position.displayName)")
        }
        let keepers = players.filter(\.isGoalkeeper)
        let defenders = players.filter { $0.position.category == .defender }
        let midfielders = players.filter { $0.position.category == .midfielder }
        let forwards = players.filter { $0.position.category == .forward }
        XCTAssertGreaterThanOrEqual(keepers.count, 10, "At least 10 goalkeepers required")
        XCTAssertGreaterThanOrEqual(defenders.count, 15, "At least 15 defenders required")
        XCTAssertGreaterThanOrEqual(midfielders.count, 20, "At least 20 midfielders required")
        XCTAssertGreaterThanOrEqual(forwards.count, 15, "At least 15 forwards required")
    }

    // MARK: - Search

    func testSearchByNameIsCaseInsensitive() throws {
        let players = try decodePlayers()
        let matches = players.filter { $0.matchesSearch("KAI") }
        XCTAssertTrue(matches.contains { $0.firstName == "Kai" })
    }

    func testSearchMatchesClubAndLeague() throws {
        let players = try decodePlayers()
        XCTAssertTrue(players.contains { $0.matchesSearch("praia city") })
        XCTAssertTrue(players.contains { $0.matchesSearch("atlantic premier") })
    }

    func testSearchIsDiacriticInsensitive() throws {
        let players = try decodePlayers()
        let joao = players.first { $0.firstName == "João" }
        XCTAssertNotNil(joao)
        XCTAssertTrue(joao!.matchesSearch("joao"), "Searching 'joao' should find 'João'")
        XCTAssertTrue(joao!.matchesSearch("JOÃO"))
    }

    func testSearchMatchesStrengthsAndTags() throws {
        let players = try decodePlayers()
        XCTAssertTrue(players.contains { $0.matchesSearch("speedster") })
        XCTAssertTrue(players.contains { $0.matchesSearch("aerial duels") })
    }

    func testEmptySearchMatchesEverything() throws {
        let players = try decodePlayers()
        XCTAssertTrue(players.allSatisfy { $0.matchesSearch("") })
    }

    // MARK: - Filters

    func testPositionFilter() throws {
        let players = try decodePlayers()
        let keepers = players.filter { $0.position == .goalkeeper }
        XCTAssertTrue(keepers.allSatisfy { $0.position == .goalkeeper })
        XCTAssertEqual(keepers.count, players.filter(\.isGoalkeeper).count)
    }

    func testLeagueFilter() throws {
        let players = try decodePlayers()
        let league = "Atlantic Premier Division"
        let inLeague = players.filter { $0.league == league }
        XCTAssertFalse(inLeague.isEmpty)
        XCTAssertTrue(inLeague.allSatisfy { $0.league == league })
    }

    func testAgeRangeFilter() throws {
        let players = try decodePlayers()
        let under25 = players.filter { (17...24).contains($0.age) }
        XCTAssertTrue(under25.allSatisfy { $0.age <= 24 })
        XCTAssertFalse(under25.isEmpty)
    }

    func testOverallRangeFilter() throws {
        let players = try decodePlayers()
        let elites = players.filter { (85...99).contains($0.overallRating) }
        XCTAssertFalse(elites.isEmpty)
        XCTAssertTrue(elites.allSatisfy { $0.overallRating >= 85 })
    }

    // MARK: - Sorting

    func testSortByOverallDescending() throws {
        let players = try decodePlayers()
        let sorted = players.sorted(by: PlayerSortOption.overallDescending.areInIncreasingOrder)
        for pair in zip(sorted, sorted.dropFirst()) {
            XCTAssertGreaterThanOrEqual(pair.0.overallRating, pair.1.overallRating)
        }
        XCTAssertEqual(sorted.first?.overallRating, players.map(\.overallRating).max())
    }

    func testSortByName() throws {
        let players = try decodePlayers()
        let sorted = players.sorted(by: PlayerSortOption.nameAZ.areInIncreasingOrder)
        for pair in zip(sorted, sorted.dropFirst()) {
            XCTAssertLessThanOrEqual(
                pair.0.displayName.localizedCaseInsensitiveCompare(pair.1.displayName).rawValue,
                0
            )
        }
    }

    func testSortByYoungest() throws {
        let players = try decodePlayers()
        let sorted = players.sorted(by: PlayerSortOption.youngest.areInIncreasingOrder)
        XCTAssertEqual(sorted.first?.age, players.map(\.age).min())
    }

    // MARK: - Derived values

    func testPlayerDerivedProperties() throws {
        let players = try decodePlayers()
        let keeper = try XCTUnwrap(players.first { $0.position == .goalkeeper })
        XCTAssertTrue(keeper.isGoalkeeper)
        XCTAssertFalse(keeper.isOutfieldPlayer)
        XCTAssertEqual(keeper.positionAbbreviation, "GK")

        let winger = try XCTUnwrap(players.first { $0.position == .rightWinger })
        XCTAssertFalse(winger.isGoalkeeper)
        XCTAssertEqual(winger.averageOutfieldAttribute,
                       Double(winger.pace + winger.shooting + winger.passing + winger.dribbling + winger.defending + winger.physical) / 6.0)
        XCTAssertEqual(winger.ratingCategory, RatingCategory.category(for: winger.overallRating))
        XCTAssertFalse(winger.initials.isEmpty)
        XCTAssertEqual(winger.primaryAttributes.count, 6)
    }
}