//
//  AppearanceSettingsView.swift
//  FootyComparePro
//

import SwiftUI

/// Appearance preferences: color scheme, accent color, compact mode and card
/// content options.
struct AppearanceSettingsView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var viewModel = container.settingsViewModel

        Form {
            Section("Appearance") {
                Picker("Theme", selection: $viewModel.appearance) {
                    Text("System").tag("system")
                    Text("Light").tag("light")
                    Text("Dark").tag("dark")
                }
                .pickerStyle(.segmented)

                Picker("Accent Color", selection: $viewModel.accentColorName) {
                    ForEach(Constants.accentColorChoices, id: \.self) { name in
                        HStack {
                            Circle()
                                .fill(AppTheme.accentColor(named: name))
                                .frame(width: 12, height: 12)
                            Text(name.capitalized)
                        }
                        .tag(name)
                    }
                }

                Toggle("Compact Mode", isOn: $viewModel.compactMode)
            }

            Section("Player Cards") {
                Toggle("Show ratings in cards", isOn: $viewModel.showRatingsInCards)
                Toggle("Show stat previews in cards", isOn: $viewModel.showStatPreviewsInCards)
            }

            Section {
                Text("The default Dark theme uses a deep navy palette. Light and System themes adapt automatically.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .formStyle(.grouped)
    }
}