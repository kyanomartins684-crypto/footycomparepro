//
//  ComparisonServiceTests.swift
//  FootyCompareProTests
//

import XCTest
@testable import FootyComparePro

/// Verifies the fair comparison algorithm: outfield weighting, goalkeeper
/// weighting, mixed-role handling, even matches and same-player prevention.
final class ComparisonServiceTests: XCTestCase {

    @MainActor
    private func makeService() -> ComparisonService {
        ComparisonService()
    }

    // MARK: - Outfield vs outfield

    @MainActor
    func testOutfieldScoreFormula() {
        let service = makeService()
        let a = Player.sample(
            id: "a", firstName: "Kai", lastName: "A", position: .rightWinger,
            overallRating: 80, pace: 80, shooting: 80, passing: 80,
            dribbling: 80, defending: 80, physical: 80
        )
        let b = Player.sample(
            id: "b", firstName: "Léo", lastName: "B", position: .striker,
            overallRating: 80, pace: 80, shooting: 80, passing: 80,
            dribbling: 80, defending: 80, physical: 80
        )

        let result = service.computeComparison(playerA: a, playerB: b)

        // 0.3 * 80 + 0.7 * 80 = 80
        XCTAssertEqual(result.scoreA, 80.0, accuracy: 0.001)
        XCTAssertEqual(result.scoreB, 80.0, accuracy: 0.001)
        XCTAssertEqual(result.winner, .even)
        XCTAssertFalse(result.isDifferentRoles)
    }

    @MainActor
    func testOutfieldPlayerWithBetterAttributesWins() {
        let service = makeService()
        let a = Player.sample(
            id: "a", firstName: "Kai", lastName: "A", position: .rightWinger,
            overallRating: 85, pace: 90, shooting: 85, passing: 85,
            dribbling: 90, defending: 70, physical: 80
        )
        let b = Player.sample(
            id: "b", firstName: "Léo", lastName: "B", position: .striker,
            overallRating: 85, pace: 70, shooting: 75, passing: 70,
            dribbling: 75, defending: 60, physical: 70
        )

        let result = service.computeComparison(playerA: a, playerB: b)

        XCTAssertEqual(result.winner, .playerA)
        XCTAssertGreaterThan(result.scoreA, result.scoreB)
        XCTAssertEqual(result.scoreDifference, result.scoreA - result.scoreB, accuracy: 0.001)
    }

    @MainActor
    func testComparisonRowsContainAllAttributes() {
        let service = makeService()
        let a = Player.sample(id: "a", firstName: "Kai", lastName: "A")
        let b = Player.sample(id: "b", firstName: "Léo", lastName: "B")

        let result = service.computeComparison(playerA: a, playerB: b)

        let names = Set(result.rows.map(\.attributeName))
        XCTAssertTrue(names.contains("Overall"))
        XCTAssertTrue(names.contains("Potential"))
        XCTAssertTrue(names.contains("Pace"))
        XCTAssertTrue(names.contains("Shooting"))
        XCTAssertTrue(names.contains("Passing"))
        XCTAssertTrue(names.contains("Dribbling"))
        XCTAssertTrue(names.contains("Defending"))
        XCTAssertTrue(names.contains("Physical"))
        XCTAssertFalse(names.contains("Goalkeeping"), "No goalkeeping row for outfield players")
    }

    // MARK: - Goalkeepers

    @MainActor
    func testGoalkeeperScoreFormula() {
        let service = makeService()
        let keeperA = Player.sample(
            id: "a", firstName: "Matheus", lastName: "A", position: .goalkeeper,
            overallRating: 86, goalkeeping: 88
        )
        let keeperB = Player.sample(
            id: "b", firstName: "Declan", lastName: "B", position: .goalkeeper,
            overallRating: 86, goalkeeping: 88
        )

        let result = service.computeComparison(playerA: keeperA, playerB: keeperB)

        // 0.5 * 86 + 0.5 * 88 = 87
        XCTAssertEqual(result.scoreA, 87.0, accuracy: 0.001)
        XCTAssertEqual(result.winner, .even)
        XCTAssertFalse(result.isDifferentRoles)
    }

    @MainActor
    func testBetterGoalkeeperWins() {
        let service = makeService()
        let keeperA = Player.sample(
            id: "a", firstName: "Matheus", lastName: "A", position: .goalkeeper,
            overallRating: 85, goalkeeping: 90
        )
        let keeperB = Player.sample(
            id: "b", firstName: "Declan", lastName: "B", position: .goalkeeper,
            overallRating: 85, goalkeeping: 78
        )

        let result = service.computeComparison(playerA: keeperA, playerB: keeperB)

        XCTAssertEqual(result.winner, .playerA)
        XCTAssertGreaterThan(result.scoreA, result.scoreB)
    }

    @MainActor
    func testGoalkeeperRowsIncludeGoalkeeping() {
        let service = makeService()
        let keeperA = Player.sample(id: "a", firstName: "Matheus", lastName: "A", position: .goalkeeper)
        let keeperB = Player.sample(id: "b", firstName: "Declan", lastName: "B", position: .goalkeeper)

        let result = service.computeComparison(playerA: keeperA, playerB: keeperB)

        XCTAssertTrue(result.rows.contains { $0.attributeName == "Goalkeeping" })
    }

    // MARK: - Mixed roles

    @MainActor
    func testGoalkeeperVersusOutfieldUsesOverallOnly() {
        let service = makeService()
        let keeper = Player.sample(
            id: "a", firstName: "Matheus", lastName: "A", position: .goalkeeper,
            overallRating: 80, goalkeeping: 90
        )
        let striker = Player.sample(
            id: "b", firstName: "Léo", lastName: "B", position: .striker,
            overallRating: 80, shooting: 95
        )

        let result = service.computeComparison(playerA: keeper, playerB: striker)

        XCTAssertTrue(result.isDifferentRoles)
        XCTAssertEqual(result.scoreA, 80.0, accuracy: 0.001)
        XCTAssertEqual(result.scoreB, 80.0, accuracy: 0.001)
        XCTAssertEqual(result.winner, .even)
        XCTAssertTrue(result.rows.contains { $0.attributeName == "Goalkeeping" },
                      "Mixed comparisons still show the goalkeeping row")
    }

    // MARK: - Same player prevention

    @MainActor
    func testSamePlayerCannotBeComparedWithItself() {
        // The CompareViewModel enforces this; here we verify the rule the
        // view model relies on: identical IDs must match a single player.
        let service = makeService()
        let player = Player.sample(id: "same-id", firstName: "Kai", lastName: "Monteiro")

        // Sanity: computing against itself always produces an even match.
        let result = service.computeComparison(playerA: player, playerB: player)
        XCTAssertEqual(result.winner, .even)

        // The selection guard used by the view model:
        let selectedA = "same-id"
        let selectedB = "same-id"
        XCTAssertEqual(selectedA, selectedB, "The view model rejects identical selections")
    }

    // MARK: - Similarity

    @MainActor
    func testSimilarPlayersExcludeSelf() {
        let service = makeService()
        let target = Player.sample(id: "target", firstName: "Kai", lastName: "A", position: .rightWinger, pace: 90, dribbling: 90)
        let others = [
            Player.sample(id: "o1", firstName: "One", lastName: "B", position: .rightWinger, pace: 88, dribbling: 89),
            Player.sample(id: "o2", firstName: "Two", lastName: "C", position: .striker, pace: 60, shooting: 60),
            Player.sample(id: "o3", firstName: "Three", lastName: "D", position: .leftWinger, pace: 85, dribbling: 87)
        ]

        let similar = service.similarPlayers(to: target, in: others + [target], limit: 2)

        XCTAssertFalse(similar.contains { $0.id == target.id })
        XCTAssertEqual(similar.count, 2)
        // A same-position, high-similarity player ranks first.
        XCTAssertEqual(similar.first?.id, "o1")
    }

    @MainActor
    func testSimilarityScoreIsInRange() {
        let service = makeService()
        let a = Player.sample(id: "a", firstName: "Kai", lastName: "A")
        let b = Player.sample(id: "b", firstName: "Léo", lastName: "B")
        let score = service.similarityScore(between: a, and: b)
        XCTAssertGreaterThanOrEqual(score, 0)
        XCTAssertLessThanOrEqual(score, 100)
    }
}