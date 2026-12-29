//
//  Date+Formatting.swift
//  FootyComparePro
//

import Foundation

extension Date {

    /// `Sep 8, 2026 at 3:42 PM`
    var mediumFormatted: String {
        formatted(date: .abbreviated, time: .shortened)
    }

    /// `09/08/2026`
    var shortFormatted: String {
        formatted(date: .numeric, time: .omitted)
    }

    /// The start of the local calendar day containing this date.
    var startOfLocalDay: Date {
        Calendar.current.startOfDay(for: self)
    }
}