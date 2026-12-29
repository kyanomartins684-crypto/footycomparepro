//
//  RatingBadgeView.swift
//  FootyComparePro
//

import SwiftUI

/// Colored circular rating badge.
struct RatingBadgeView: View {

    enum Size {
        case small
        case medium
        case large
        case extraLarge

        var diameter: CGFloat {
            switch self {
            case .small: 30
            case .medium: 40
            case .large: 64
            case .extraLarge: 84
            }
        }

        var font: Font {
            switch self {
            case .small: .system(size: 13, weight: .bold, design: .rounded)
            case .medium: .system(size: 16, weight: .bold, design: .rounded)
            case .large: .system(size: 22, weight: .bold, design: .rounded)
            case .extraLarge: .system(size: 28, weight: .bold, design: .rounded)
            }
        }
    }

    let rating: Int
    var size: Size = .medium
    var showCategory: Bool = false

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.18))
                Circle()
                    .strokeBorder(color, lineWidth: 2)
                Text("\(rating)")
                    .font(size.font)
                    .fontDesign(.rounded)
                    .foregroundStyle(color)
            }
            .frame(width: size.diameter, height: size.diameter)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Rating")
            .accessibilityValue("\(rating) out of 99")

            if showCategory {
                Text(category.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)
            }
        }
    }

    private var color: Color {
        AppTheme.color(for: rating)
    }

    private var category: RatingCategory {
        RatingCategory.category(for: rating)
    }
}

#Preview {
    HStack(spacing: 20) {
        RatingBadgeView(rating: 93, size: .large, showCategory: true)
        RatingBadgeView(rating: 84, size: .large, showCategory: true)
        RatingBadgeView(rating: 74, size: .large, showCategory: true)
        RatingBadgeView(rating: 62, size: .large, showCategory: true)
        RatingBadgeView(rating: 51, size: .large, showCategory: true)
    }
    .padding(40)
    .background(AppTheme.appBackground)
}