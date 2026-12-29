//
//  SettingsService.swift
//  FootyComparePro
//

import Foundation
import Observation
import SwiftData

/// Typed access to user settings persisted as key-value SwiftData records.
@MainActor
@Observable
final class SettingsService {

    enum Key: String {
        case launchScreen
        case defaultViewMode
        case defaultSort
        case appearance
        case accentColorName
        case compactMode
        case showRatingsInCards
        case showStatPreviewsInCards
        case confirmBeforeDeleting
        case hapticsEnabled
        case filterPosition
        case filterLeague
        case filterClub
        case filterNationality
        case filterAgeLower
        case filterAgeUpper
        case filterOverallLower
        case filterOverallUpper
        case filterFavoritesOnly
        case filterFeaturedOnly
        case favoritesSort
        case tutorialSeen
        case watchlist
    }

    private let context: ModelContext
    private var cache: [String: String] = [:]

    init(context: ModelContext) {
        self.context = context
        let descriptor = FetchDescriptor<UserSettingsRecord>()
        if let records = try? context.fetch(descriptor) {
            cache = Dictionary(uniqueKeysWithValues: records.map { ($0.key, $0.value) })
        }
    }

    // MARK: - Storage

    func string(for key: Key) -> String? {
        cache[key.rawValue]
    }

    func set(_ value: String?, for key: Key) {
        cache[key.rawValue] = value
        let rawKey = key.rawValue
        let descriptor = FetchDescriptor<UserSettingsRecord>(
            predicate: #Predicate { $0.key == rawKey }
        )
        let existing = try? context.fetch(descriptor).first
        if let existing {
            if let value {
                existing.value = value
            } else {
                context.delete(existing)
            }
        } else if let value {
            context.insert(UserSettingsRecord(key: key.rawValue, value: value))
        }
        try? context.save()
    }

    func double(for key: Key, defaultValue: Double) -> Double {
        guard let raw = string(for: key), let value = Double(raw) else { return defaultValue }
        return value
    }

    func set(_ value: Double, for key: Key) {
        set(String(value), for: key)
    }

    func bool(for key: Key, defaultValue: Bool) -> Bool {
        guard let raw = string(for: key) else { return defaultValue }
        return (raw as NSString).boolValue
    }

    func set(_ value: Bool, for key: Key) {
        set(value ? "true" : "false", for: key)
    }

    // MARK: - General

    /// "home" or "last"
    var launchScreen: String {
        get { string(for: .launchScreen) ?? "home" }
        set { set(newValue, for: .launchScreen) }
    }

    var defaultViewMode: PlayerViewMode {
        get { PlayerViewMode(rawValue: string(for: .defaultViewMode) ?? "") ?? .grid }
        set { set(newValue.rawValue, for: .defaultViewMode) }
    }

    var defaultSort: PlayerSortOption {
        get { PlayerSortOption(rawValue: string(for: .defaultSort) ?? "") ?? .overallDescending }
        set { set(newValue.rawValue, for: .defaultSort) }
    }

    var tutorialSeen: Bool {
        get { bool(for: .tutorialSeen, defaultValue: false) }
        set { set(newValue, for: .tutorialSeen) }
    }

    /// IDs of players on the scouting watchlist.
    var watchlistIDs: [String] {
        get {
            guard let raw = string(for: .watchlist), !raw.isEmpty else { return [] }
            return raw.split(separator: ",").map(String.init)
        }
        set { set(newValue.joined(separator: ","), for: .watchlist) }
    }

    var favoritesSort: PlayerSortOption {
        get { PlayerSortOption(rawValue: string(for: .favoritesSort) ?? "") ?? .overallDescending }
        set { set(newValue.rawValue, for: .favoritesSort) }
    }

    var hapticsEnabled: Bool {
        get { bool(for: .hapticsEnabled, defaultValue: true) }
        set { set(newValue, for: .hapticsEnabled) }
    }

    var confirmBeforeDeleting: Bool {
        get { bool(for: .confirmBeforeDeleting, defaultValue: true) }
        set { set(newValue, for: .confirmBeforeDeleting) }
    }

    // MARK: - Appearance

    /// "system", "light" or "dark"
    var appearance: String {
        get { string(for: .appearance) ?? "system" }
        set { set(newValue, for: .appearance) }
    }

    var accentColorName: String {
        get { string(for: .accentColorName) ?? "blue" }
        set { set(newValue, for: .accentColorName) }
    }

    var compactMode: Bool {
        get { bool(for: .compactMode, defaultValue: false) }
        set { set(newValue, for: .compactMode) }
    }

    var showRatingsInCards: Bool {
        get { bool(for: .showRatingsInCards, defaultValue: true) }
        set { set(newValue, for: .showRatingsInCards) }
    }

    var showStatPreviewsInCards: Bool {
        get { bool(for: .showStatPreviewsInCards, defaultValue: true) }
        set { set(newValue, for: .showStatPreviewsInCards) }
    }

    // MARK: - Data

    /// Deletes every settings record (part of "Reset all local data").
    func clearAllSettings() {
        let descriptor = FetchDescriptor<UserSettingsRecord>()
        if let records = try? context.fetch(descriptor) {
            for record in records {
                context.delete(record)
            }
        }
        try? context.save()
        cache = [:]
    }
}