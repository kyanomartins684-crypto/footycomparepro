//
//  GeneralSettingsView.swift
//  FootyComparePro
//

import SwiftUI

/// General preferences: launch behavior, defaults, deletion confirmation.
struct GeneralSettingsView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var viewModel = container.settingsViewModel

        Form {
            Section("Startup") {
                Picker("Launch Screen", selection: $viewModel.launchScreen) {
                    Text("Home").tag("home")
                    Text("Last Opened Section").tag("last")
                }
            }

            Section("Defaults") {
                Picker("Default Player Display", selection: $viewModel.defaultViewMode) {
                    ForEach(PlayerViewMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                Picker("Default Sort Order", selection: $viewModel.defaultSort) {
                    ForEach(PlayerSortOption.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
            }

            Section("Behavior") {
                Toggle("Confirm before deleting data", isOn: $viewModel.confirmBeforeDeleting)
            }

            Section {
                Text("Preferences are stored locally on this Mac with SwiftData.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .formStyle(.grouped)
    }
}