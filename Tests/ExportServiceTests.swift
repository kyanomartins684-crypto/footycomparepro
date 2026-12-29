//
//  ExportServiceTests.swift
//  FootyCompareProTests
//

import XCTest
@testable import FootyComparePro

/// Verifies CSV escaping and that exports are generated from real app data.
final class ExportServiceTests: XCTestCase {

    // MARK: - CSV field escaping

    func testPlainFieldIsNotQuoted() {
        XCTAssertEqual(ExportService.csvField("Praia City FC"), "Praia City FC")
    }

    func testFieldWithCommaIsQuoted() {
        XCTAssertEqual(ExportService.csvField("Northbridge, United"), "\"Northbridge, United\"")
    }

    func testFieldWithQuotesAreEscaped() {
        XCTAssertEqual(ExportService.csvField("Say \"Hi\""), "\"Say \"\"Hi\"\"\"")
    }

    func testFieldWithNewlineIsQuoted() {
        XCTAssertEqual(ExportService.csvField("Line 1\nLine 2"), "\"Line 1\nLine 2\"")
    }

    // MARK: - Player CSV

    func testPlayerCSVContainsHeaderAndRows() {
        let playerA = Player.sample(id: "a", firstName: "Kai", lastName: "Monteiro", club: "Praia City FC", overallRating: 90)
        let playerB = Player.sample(id: "b", firstName: "Léo", lastName: "Santos", club: "Golden, Bay", overallRating: 91)

        let csv = ExportService.playersCSV([playerA, playerB])
        let lines = csv.components(separatedBy: "\n")

        XCTAssertEqual(lines.first, ExportService.playerCSVHeader)
        XCTAssertEqual(lines.count, 3)
        XCTAssertTrue(lines[1].contains("Kai Monteiro"))
        XCTAssertTrue(lines[1].contains("Praia City FC"))
        // Comma inside a club name must be escaped in the row.
        XCTAssertTrue(lines[2].contains("\"Golden, Bay\""))
        XCTAssertTrue(lines[2].contains("91"))
    }

    // MARK: - Player summary

    func testPlayerSummaryContainsKeyStats() {
        let player = Player.sample(
            firstName: "Kai",
            lastName: "Monteiro",
            club: "Praia City FC",
            position: .rightWinger,
            overallRating: 90,
            potentialRating: 93,
            pace: 94
        )
        let summary = ExportService.playerSummaryText(player)

        XCTAssertTrue(summary.contains("Player: Kai Monteiro"))
        XCTAssertTrue(summary.contains("Club: Praia City FC"))
        XCTAssertTrue(summary.contains("Position: Right Winger"))
        XCTAssertTrue(summary.contains("Overall Rating: 90"))
        XCTAssertTrue(summary.contains("Pace: 94"))
        XCTAssertTrue(summary.contains("Potential: 93"))
    }

    // MARK: - Comparison exports

    @MainActor
    func testComparisonCSVContainsRowsAndWinner() {
        let service = ComparisonService()
        let a = Player.sample(id: "a", firstName: "Kai", lastName: "Monteiro", overallRating: 90, pace: 94)
        let b = Player.sample(id: "b", firstName: "Léo", lastName: "Santos", overallRating: 91, pace: 86)
        let result = service.computeComparison(playerA: a, playerB: b)

        let csv = ExportService.comparisonCSV(result)
        XCTAssertTrue(csv.contains("Attribute,Kai Monteiro,Léo Santos,Difference,Leader"))
        XCTAssertTrue(csv.contains("Overall"))
        XCTAssertTrue(csv.contains("Pace"))
        XCTAssertTrue(csv.contains("Winner"))
    }

    @MainActor
    func testComparisonTextReportContainsResult() {
        let service = ComparisonService()
        let a = Player.sample(id: "a", firstName: "Kai", lastName: "Monteiro", overallRating: 90)
        let b = Player.sample(id: "b", firstName: "Léo", lastName: "Santos", overallRating: 91)
        let result = service.computeComparison(playerA: a, playerB: b)

        let report = ExportService.comparisonTextReport(result)
        XCTAssertTrue(report.contains("COMPARISON REPORT"))
        XCTAssertTrue(report.contains("Kai Monteiro"))
        XCTAssertTrue(report.contains("Léo Santos"))
        XCTAssertTrue(report.contains("Method:"))
        XCTAssertTrue(report.contains("Analysis:"))
    }

    // MARK: - Squad summary

    @MainActor
    func testSquadSummaryContainsNameFormationAndPlayers() {
        let players = [
            Player.sample(id: "a", firstName: "Kai", lastName: "Monteiro", position: .rightWinger),
            Player.sample(id: "b", firstName: "Léo", lastName: "Santos", position: .striker)
        ]
        let summary = ExportService.squadSummaryText(name: "My Dream XI", formation: .f433, players: players)

        XCTAssertTrue(summary.contains("SQUAD SUMMARY — My Dream XI"))
        XCTAssertTrue(summary.contains("Formation: 4-3-3"))
        XCTAssertTrue(summary.contains("Kai Monteiro"))
        XCTAssertTrue(summary.contains("Léo Santos"))
        XCTAssertTrue(summary.contains("Average Overall:"))
    }

    // MARK: - Document wrapper

    func testExportDocumentWrapsContent() throws {
        let document = ExportDocument(content: "Hello, world")
        let wrapper = try document.makeFileWrapper()
        let data = try XCTUnwrap(wrapper.regularFileContents)
        XCTAssertEqual(String(data: data, encoding: .utf8), "Hello, world")
    }
}