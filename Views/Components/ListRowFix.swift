//
//  ListRowFix.swift
//  FootyComparePro
//

import SwiftUI

/// A horizontal row that keeps its text inside the row width so the window
/// does not grow when long strings appear.
struct BoundedRow<Content: View>: View {

    @ViewBuilder var content: () -> Content

    var body: some View {
        HStack(spacing: 8) {
            content()
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
