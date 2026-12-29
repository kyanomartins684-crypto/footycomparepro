//
//  UsageLimitService.swift
//  FootyComparePro
//

import Foundation
import Observation
import SwiftData

/// Tracks the free tier's daily comparison limit with automatic rollover when
/// a new local calendar day begins.
@MainActor
@Observable
final class UsageLimitService {

    let dailyFreeLimit: Int

    private let context: ModelContext
    private(set) var todayCount: Int = 0
    private var trackedDay: Date

    init(context: ModelContext, dailyFreeLimit: Int = Constants.freeComparisonDailyLimit) {
        self.context = context
        self.dailyFreeLimit = dailyFreeLimit
        let today = Date().startOfLocalDay
        self.trackedDay = today
        self.todayCount = fetchCount(on: today)
    }

    /// Resets the tracked day when a new calendar day begins.
    /// Call before every read/write; the public `now` parameter keeps the
    /// logic testable.
    func refresh(now: Date = Date()) {
        let day = now.startOfLocalDay
        guard day != trackedDay else { return }
        trackedDay = day
        todayCount = fetchCount(on: day)
    }

    /// How many free comparisons remain today. `nil` means unlimited (Pro).
    func remainingComparisons(isPremium: Bool, now: Date = Date()) -> Int? {
        guard !isPremium else { return nil }
        refresh(now: now)
        return max(0, dailyFreeLimit - todayCount)
    }

    /// Whether a free user may complete another comparison right now.
    func canPerformComparison(isPremium: Bool, now: Date = Date()) -> Bool {
        guard !isPremium else { return true }
        refresh(now: now)
        return todayCount < dailyFreeLimit
    }

    /// Records one completed comparison for today.
    func recordComparison(now: Date = Date()) {
        refresh(now: now)
        todayCount += 1
        let record = fetchRecord(on: trackedDay) ?? createRecord(on: trackedDay)
        record.comparisonCount = todayCount
        try? context.save()
    }

    /// Clears today's usage (used by the Data settings and tests).
    func resetUsage() {
        refresh()
        let record = fetchRecord(on: trackedDay)
        record?.comparisonCount = 0
        todayCount = 0
        try? context.save()
    }

    /// Removes all usage history.
    func clearAllHistory() {
        let descriptor = FetchDescriptor<UsageRecord>()
        if let records = try? context.fetch(descriptor) {
            for record in records {
                context.delete(record)
            }
        }
        try? context.save()
        trackedDay = Date().startOfLocalDay
        todayCount = 0
    }

    // MARK: - Private

    private func fetchCount(on day: Date) -> Int {
        fetchRecord(on: day)?.comparisonCount ?? 0
    }

    private func fetchRecord(on day: Date) -> UsageRecord? {
        let descriptor = FetchDescriptor<UsageRecord>()
        guard let records = try? context.fetch(descriptor) else { return nil }
        return records.first { Calendar.current.isDate($0.usageDate, inSameDayAs: day) }
    }

    private func createRecord(on day: Date) -> UsageRecord {
        let record = UsageRecord(usageDate: day, comparisonCount: 0)
        context.insert(record)
        return record
    }
}