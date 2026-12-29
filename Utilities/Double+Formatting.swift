//
//  Double+Formatting.swift
//  FootyComparePro
//

import Foundation

extension Double {

    /// `84.5`
    var oneDecimalString: String {
        String(format: "%.1f", self)
    }

    /// `84`
    var wholeString: String {
        String(format: "%.0f", self)
    }
}