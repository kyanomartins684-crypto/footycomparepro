//
//  CustomPlayerServiceTests.swift
//  FootyCompareProTests
//

import SwiftData
import XCTest
@testable import FootyComparePro

/// Verifies custom player validation rules and SwiftData CRUD.
@MainActor
final class CustomPlayerServiceTests: XCTestCase {

    private var container: ModelContainer!

    override func setUp() async throws {
        let schema = Schema([CustomPlayerRecord.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [configuration])
    }

    override func tearDown() async throws {
        container = nil
    }

    private func makeService() -> CustomPlayerService {
        CustomPlayerService(context: container.mainContext)
    }

    private func validForm() -> CustomPlayerForm {
        var form = CustomPlayerForm()
        form.firstName = "Ada"
        form.lastName = "Lovelace"
        form.clubName = "Meridian City"
        form.primaryPosition = .centralMidfielder
        form.overallRating = 80
        form.potentialRating = 85
        return form
    }

    // MARK: - Validation

    func testValidFormPassesValidation() throws {
        XCTAssertNoThrow(try CustomPlayerValidator.validate(validForm()))
    }

    func testEmptyNamesAreRejected() {
        var form = validForm()
        form.firstName = "   "
        XCTAssertThrowsError(try CustomPlayerValidator.validate(form)) { error in
            XCTAssertEqual(error as? ValidationError, .requiredField("First name"))
        }

        form = validForm()
        form.lastName = ""
        XCTAssertThrowsError(try CustomPlayerValidator.validate(form)) { error in
            XCTAssertEqual(error as? ValidationError, .requiredField("Last name"))
        }
    }

    func testEmptyClubIsRejected() {
        var form = validForm()
        form.clubName = ""
        XCTAssertThrowsError(try CustomPlayerValidator.validate(form)) { error in
            XCTAssertEqual(error as? ValidationError, .requiredField("Club"))
        }
    }

    func testMissingPositionIsRejected() {
        var form = validForm()
        form.primaryPosition = nil
        XCTAssertThrowsError(try CustomPlayerValidator.validate(form)) { error in
            XCTAssertEqual(error as? ValidationError, .requiredField("Primary position"))
        }
    }

    func testOutOfRangeValuesAreRejected() {
        var form = validForm()
        form.age = 15
        XCTAssertThrowsError(try CustomPlayerValidator.validate(form))

        form = validForm()
        form.heightCentimeters = 140
        XCTAssertThrowsError(try CustomPlayerValidator.validate(form))

        form = validForm()
        form.weightKilograms = 130
        XCTAssertThrowsError(try CustomPlayerValidator.validate(form))

        form = validForm()
        form.shirtNumber = 0
        XCTAssertThrowsError(try CustomPlayerValidator.validate(form))
    }

    func testPotentialBelowOverallRequiresConfirmation() {
        var form = validForm()
        form.overallRating = 90
        form.potentialRating = 80

        XCTAssertThrowsError(try CustomPlayerValidator.validate(form)) { error in
            XCTAssertEqual(error as? ValidationError, .potentialBelowOverall)
        }

        // Allowed once the user confirms.
        XCTAssertNoThrow(try CustomPlayerValidator.validate(form, allowLowPotential: true))
    }

    // MARK: - CRUD

    func testCreatePlayerProducesRecordAndPlayer() throws {
        let service = makeService()
        let record = try service.createPlayer(from: validForm())

        XCTAssertEqual(record.firstName, "Ada")
        XCTAssertEqual(service.count, 1)

        let player = record.player
        XCTAssertTrue(player.isCustomPlayer)
        XCTAssertEqual(player.displayName, "Ada Lovelace")
        XCTAssertEqual(player.position, .centralMidfielder)
        XCTAssertEqual(player.overallRating, 80)
    }

    func testUpdatePlayer() throws {
        let service = makeService()
        let record = try service.createPlayer(from: validForm())

        var form = validForm()
        form.firstName = "Grace"
        form.lastName = "Hopper"
        form.overallRating = 88
        form.potentialRating = 92
        try service.updatePlayer(record, with: form)

        XCTAssertEqual(record.firstName, "Grace")
        XCTAssertEqual(record.overallRating, 88)
        XCTAssertEqual(service.players.first?.displayName, "Grace Hopper")
    }

    func testUpdateRejectsInvalidForm() throws {
        let service = makeService()
        let record = try service.createPlayer(from: validForm())

        var invalid = validForm()
        invalid.firstName = ""
        XCTAssertThrowsError(try service.updatePlayer(record, with: invalid))
        XCTAssertEqual(record.firstName, "Ada", "Record must be unchanged after a failed update")
    }

    func testDeletePlayer() throws {
        let service = makeService()
        let record = try service.createPlayer(from: validForm())
        XCTAssertEqual(service.count, 1)

        service.deletePlayer(record)
        XCTAssertEqual(service.count, 0)
    }

    func testClearAll() throws {
        let service = makeService()
        _ = try service.createPlayer(from: validForm())
        _ = try service.createPlayer(from: validForm())
        XCTAssertEqual(service.count, 2)

        service.clearAll()
        XCTAssertEqual(service.count, 0)
    }

    func testTagParsing() {
        XCTAssertEqual(CustomPlayerViewModel.parseTags("Pace,  Dribbling ,, Crossing"), ["Pace", "Dribbling", "Crossing"])
        XCTAssertEqual(CustomPlayerViewModel.parseTags(""), [])
    }
}