//
//  HelpSettingsView.swift
//  FootyComparePro
//

import SwiftUI

/// Help panel with quick guides and support contact.
struct HelpSettingsView: View {

    @State private var presentedTopic: HelpView.Topic?

    var body: some View {
        Form {
            Section("Quick Guides") {
                Button {
                    presentedTopic = .compare
                } label: {
                    Label("How to compare players", systemImage: "arrow.left.arrow.right")
                }
                .buttonStyle(.plain)

                Button {
                    presentedTopic = .squad
                } label: {
                    Label("How to build a squad", systemImage: "person.3.fill")
                }
                .buttonStyle(.plain)

                Button {
                    presentedTopic = .customPlayers
                } label: {
                    Label("How to create custom players", systemImage: "person.crop.circle.badge.plus")
                }
                .buttonStyle(.plain)

                Button {
                    presentedTopic = .subscriptions
                } label: {
                    Label("How subscriptions work", systemImage: "crown.fill")
                }
                .buttonStyle(.plain)
            }

            Section("Support") {
                if let url = URL(string: "mailto:\(Constants.supportEmail)") {
                    Link("Contact Support", destination: url)
                } else {
                    Text("Contact Support: \(Constants.supportEmail)")
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Text("We typically reply within 2 business days.")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .formStyle(.grouped)
        .sheet(item: $presentedTopic) { topic in
            HelpView(topic: topic)
        }
    }
}