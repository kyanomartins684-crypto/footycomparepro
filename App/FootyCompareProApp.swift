//
//  FootyCompareProApp.swift
//  FootyComparePro
//

import SwiftData
import SwiftUI

@main
struct FootyCompareProApp: App {

    /// The SwiftData container backing every persistent store in the app.
    private let modelContainer: ModelContainer
    private let appContainer: AppContainer

    init() {
        let schema = Schema([
            FavoritePlayerRecord.self,
            SavedComparisonRecord.self,
            UserSettingsRecord.self,
            UsageRecord.self,
            CustomPlayerRecord.self,
            SquadRecord.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // Fall back to an in-memory store so the app never crashes at
            // launch even if the on-disk store is corrupt.
            let memoryConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            modelContainer = try! ModelContainer(for: schema, configurations: [memoryConfiguration])
        }

        appContainer = AppContainer(modelContext: modelContainer.mainContext)
    }

    var body: some Scene {
        #if os(macOS)
        WindowGroup {
            MainWindowView()
                .environment(appContainer)
        }
        .defaultSize(width: 1280, height: 820)
        .windowResizability(.contentMinSize)

        Settings {
            SettingsView()
                .environment(appContainer)
        }
        #else
        WindowGroup {
            MainWindowView()
                .environment(appContainer)
        }
        #endif
    }
}