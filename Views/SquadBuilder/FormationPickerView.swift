//
//  FormationPickerView.swift
//  FootyComparePro
//

import SwiftUI

/// Horizontal row of formation chips.
struct FormationPickerView: View {

    @Binding var selection: Formation

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Formation.allCases) { formation in
                FilterChipView(
                    title: formation.rawValue,
                    isSelected: selection == formation
                ) {
                    selection = formation
                }
            }
        }
        .accessibilityLabel("Formation picker")
    }
}

#Preview {
    FormationPickerView(selection: .constant(.f433))
        .padding(40)
}