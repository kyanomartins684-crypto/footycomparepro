//
//  SettingsView.swift
//  FootyComparePro
//

import SwiftUI

/// Full settings window (used both by the macOS Settings scene and the
/// in-app Settings section).
struct SettingsView: View {

    var body: some View {
        TabView {
            GeneralSettingsView()
                .tabItem {
                    Label("General", systemImage: "gearshape")
                }

            AppearanceSettingsView()
                .tabItem {
                    Label("Appearance", systemImage: "paintbrush")
                }

            SubscriptionSettingsView()
                .tabItem {
                    Label("Subscription", systemImage: "crown.fill")
                }

            DataSettingsView()
                .tabItem {
                    Label("Data", systemImage: "externaldrive")
                }

            AboutView()
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }

            HelpSettingsView()
                .tabItem {
                    Label("Help", systemImage: "questionmark.circle")
                }
        }
        .frame(width: 640, height: 520)
    }
}

#Preview {
    SettingsView()
}