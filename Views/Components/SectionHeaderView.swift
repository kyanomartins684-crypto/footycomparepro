//
//  SectionHeaderView.swift
//  FootyComparePro
//

import SwiftUI

/// Title + optional subtitle used above sections.
struct SectionHeaderView: View {

    let title: String
    var subtitle: String?
    var trailing: AnyView?

    init(title: String, subtitle: String? = nil, @ViewBuilder trailing: () -> some View = { EmptyView() }) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = AnyView(trailing())
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                if let subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer()
            if let trailing {
                trailing
            }
        }
    }
}

#Preview {
    SectionHeaderView(title: "Player Database", subtitle: "Scout talent, compare attributes, and build your perfect squad.")
        .padding(40)
}