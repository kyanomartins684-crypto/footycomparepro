//
//  UsageLimitServiceTests.swift
//  FootyCompareProTests
//

import SwiftData
import XCTest
@testable import FootyComparePro

/// Verifies the daily free comparison limit and the automatic rollover when a
/// new local calendar day begins.
@MainActor
final class UsageLimitServiceTests: XCTestCase {

    private var container: ModelContainer!

    override func setUp() async throws {
        let schema = Schema([UsageRecord.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        container = try ModelContainer(for: schema, configurations: [configuration])
    }

    override func tearDown() async throws {
        container = nil
    }

    private func makeService() -> UsageLimitService {
        UsageLimitService(context: container.mainContext)
    }

    // MARK: - Daily limit

    func testFreeUsersStartWithFullDailyAllowance() {
        let service = makeService()
        XCTAssertEqual(service.remainingComparisons(isPremium: false), 5)
        XCTAssertTrue(service.canPerformComparison(isPremium: false))
    }

    func testProUsersAreUnlimited() {
        let service = makeService()
        XCTAssertNil(service.remainingComparisons(isPremium: true))
        XCTAssertTrue(service.canPerformComparison(isPremium: true))
    }

    func testFifthComparisonStillAllowedButSixthIsBlocked() {
        let service = makeService()
        for _ in 0..<5 {
            XCTAssertTrue(service.canPerformComparison(isPremium: false))
            service.recordComparison()
        }
        XCTAssertEqual(service.remainingComparisons(isPremium: false), 0)
        XCTAssertFalse(service.canPerformComparison(isPremium: false))
    }

    func testUsageIsPersistedInSwiftData() throws {
        let service = makeService()
        service.recordComparison()
        service.recordComparison()

        // A brand-new service instance over the same store sees the same count.
        let reloaded = UsageLimitService(context: container.mainContext)
        XCTAssertEqual(reloaded.remainingComparisons(isPremium: false), 3)

        let descriptor = FetchDescriptor<UsageRecord>()
        let records = try container.mainContext.fetch(descriptor)
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records.first?.comparisonCount, 2)
    }

    // MARK: - Date rollover

    func testNewDayResetsTheLimit() {
        let service = makeService()
        for _ in 0..<5 {
            service.recordComparison()
        }
        XCTAssertEqual(service.remainingComparisons(isPremium: false), 0)

        // Simulate the next calendar day.
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        service.refresh(now: tomorrow)

        XCTAssertEqual(service.remainingComparisons(isPremium: false, now: tomorrow), 5)
        XCTAssertTrue(service.canPerformComparison(isPremium: false, now: tomorrow))
    }

    func testMultipleDaysKeepSeparateCounts() {
        let service = makeService()
        service.recordComparison() // today

        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        service.refresh(now: tomorrow)
        service.recordComparison(now: tomorrow)
        service.recordComparison(now: tomorrow)

        // Back to today: only 1 counted.
        service.refresh(now: Date())
        XCTAssertEqual(service.remainingComparisons(isPremium: false), 4)

        // Tomorrow still has its own record with 2.
        service.refresh(now: tomorrow)
        XCTAssertEqual(service.remainingComparisons(isPremium: false, now: tomorrow), 3)
    }

    func testResetUsage() {
        let service = makeService()
        service.recordComparison()
        service.recordComparison()
        service.resetUsage()
        XCTAssertEqual(service.remainingComparisons(isPremium: false), 5)
    }

    func testClearAllHistory() throws {
        let service = makeService()
        service.recordComparison()
        service.clearAllHistory()
        let descriptor = FetchDescriptor<UsageRecord>()
        let records = try container.mainContext.fetch(descriptor)
        XCTAssertTrue(records.isEmpty)
        XCTAssertEqual(service.remainingComparisons(isPremium: false), 5)
    }
}