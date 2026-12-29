//
//  SearchFieldView.swift
//  FootyComparePro
//

import SwiftUI

/// Search text field with a magnifying glass and a clear button.
/// Optionally binds to a `@FocusState` so Command+F can focus it.
struct SearchFieldView: View {

    @Binding var text: String
    var placeholder: String = "Search players…"
    var focus: FocusState<Bool>.Binding?

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppTheme.secondaryText)

            if let focus {
                TextField(placeholder, text: $text)
                    .textFieldStyle(.plain)
                    .focused(focus)
            } else {
                TextField(placeholder, text: $text)
                    .textFieldStyle(.plain)
            }

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .buttonStyle(.plain)
                .platformHelp("Clear search")
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(AppTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(AppTheme.separatorColor, lineWidth: 1)
        )
        .accessibilityLabel(placeholder)
    }
}

#Preview {
    SearchFieldView(text: .constant("Kai"))
        .padding(40)
        .frame(width: 320)
}