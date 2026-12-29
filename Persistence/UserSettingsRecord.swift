//
//  UserSettingsRecord.swift
//  FootyComparePro
//

import Foundation
import SwiftData

/// Simple key-value persistence for app settings, stored in SwiftData.
@Model
final class UserSettingsRecord {
    @Attribute(.unique) var key: String
    var value: String

    init(key: String, value: String) {
        self.key = key
        self.value = value
    }
}