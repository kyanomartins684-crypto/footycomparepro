//
//  UsageRecord.swift
//  FootyComparePro
//

import Foundation
import SwiftData

/// Tracks how many free comparisons were completed on a given local day.
/// A fresh record is created automatically when a new calendar day begins.
@Model
final class UsageRecord {
    var usageDate: Date
    var comparisonCount: Int

    init(usageDate: Date, comparisonCount: Int = 0) {
        self.usageDate = usageDate
        self.comparisonCount = comparisonCount
    }
}