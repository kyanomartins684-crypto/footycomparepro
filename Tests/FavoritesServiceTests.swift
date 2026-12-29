//
//  FavoritesServiceTests.swift
//  FootyCompareProTests
//

import SwiftData
import XCTest
@testable import FootyComparePro

/// Verifies favorites toggle and persistence across service instances.
@MainActor
final class FavoritesServiceTests: XCTestCase {

    private var container: ModelContainer!
    private var repository: PlayerRepository!

    override func setUp() async throws {
        let schema = Schema([
            FavoritePlayerRecord.self,
            CustomPlayerRecord.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [configuration])

        let customPlayers = CustomPlayerService(context: container.mainContext)
        repository = PlayerRepository(customPlayerService: customPlayers)
    }

    override func tearDown() async throws {
        container = nil
        repository = nil
    }

    private func makeService() -> FavoritesService {
        FavoritesService(context: container.mainContext, repository: repository)
    }

    func testToggleAddsThenRemoves() {
        let service = makeService()
        let player = Player.sample(id: "p1", firstName: "Kai", lastName: "Monteiro")

        XCTAssertFalse(service.isFavorite(playerID: "p1"))
        XCTAssertTrue(service.toggleFavorite(player))
        XCTAssertTrue(service.isFavorite(playerID: "p1"))
        XCTAssertEqual(service.count, 1)

        XCTAssertFalse(service.toggleFavorite(player))
        XCTAssertFalse(service.isFavorite(playerID: "p1"))
        XCTAssertEqual(service.count, 0)
    }

    func testFavoritesPersistAcrossServiceInstances() {
        let player = Player.sample(id: "p2", firstName: "Léo", lastName: "Santos", overallRating: 91)

        let first = makeService()
        first.addFavorite(player)

        // Fresh service over the same store must still see the favorite.
        let second = makeService()
        XCTAssertTrue(second.isFavorite(playerID: "p2"))
        XCTAssertEqual(second.count, 1)

        let resolved = second.favoritePlayers()
        XCTAssertEqual(resolved.first?.id, "p2")
        XCTAssertEqual(resolved.first?.displayName, "Léo Santos")
    }

    func testAddingSamePlayerTwiceKeepsSingleRecord() {
        let service = makeService()
        let player = Player.sample(id: "p3", firstName: "Nuno", lastName: "Figueiredo")

        service.addFavorite(player)
        service.addFavorite(player)

        XCTAssertEqual(service.count, 1)
    }

    func testRemoveByID() {
        let service = makeService()
        let player = Player.sample(id: "p4", firstName: "Samuel", lastName: "Adeyemi")

        service.addFavorite(player)
        service.removeFavorite(playerID: "p4")

        XCTAssertEqual(service.count, 0)
    }

    func testFavoriteSnapshotFallsBackWhenPlayerIsGone() {
        let service = makeService()
        let player = Player.sample(id: "ghost", firstName: "Ghost", lastName: "Player", club: "Old Club")
        service.addFavorite(player)

        // The bundled database has no "ghost" player, so resolution must use
        // the stored snapshot.
        let resolved = service.favoritePlayers()
        XCTAssertEqual(resolved.first?.displayName, "Ghost Player")
    }

    func testClearAllRemovesEveryFavorite() {
        let service = makeService()
        service.addFavorite(Player.sample(id: "p5", firstName: "A", lastName: "One"))
        service.addFavorite(Player.sample(id: "p6", firstName: "B", lastName: "Two"))

        service.clearAll()
        XCTAssertEqual(service.count, 0)
    }

    func testCustomPlayersCanBeFavorited() {
        let service = makeService()
        let custom = Player.sample(
            id: "custom-11111111-1111-1111-1111-111111111111",
            firstName: "My",
            lastName: "Creation",
            club: "My Club"
        )
        XCTAssertTrue(custom.isCustomPlayer)

        service.addFavorite(custom)
        XCTAssertTrue(service.isFavorite(playerID: custom.id))
        XCTAssertTrue(service.favoritePlayers().first?.isCustomPlayer == true)
    }
}