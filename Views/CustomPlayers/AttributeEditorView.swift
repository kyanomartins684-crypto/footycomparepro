//
//  AttributeEditorView.swift
//  FootyComparePro
//

import SwiftUI

/// One attribute slider row with a live value and color.
struct AttributeEditorView: View {

    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.callout)
                .foregroundStyle(AppTheme.primaryText)
                .frame(width: 110, alignment: .leading)

            Slider(
                value: Binding(
                    get: { Double(value) },
                    set: { value = Int($0.rounded()) }
                ),
                in: Double(range.lowerBound)...Double(range.upperBound),
                step: 1
            ) {
                Text(title)
            }
            .tint(color)

            Text("\(value)")
                .font(.callout.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(color)
                .frame(width: 34, alignment: .trailing)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue("\(value)")
    }
}

#Preview {
    Form {
        AttributeEditorView(title: "Pace", value: .constant(82), range: 1...99, color: AppTheme.accentBlue)
        AttributeEditorView(title: "Shooting", value: .constant(91), range: 1...99, color: AppTheme.accentGold)
    }
    .formStyle(.grouped)
    .frame(width: 460, height: 200)
    .padding(40)
}