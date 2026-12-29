//
//  PlayerAvatarView.swift
//  FootyComparePro
//
//  Lightweight circular player icon drawn with SwiftUI. No bitmap cache, so it
//  works the same on macOS, iPhone and iPad.
//

import SwiftUI

struct PlayerAvatarView: View {

    let player: Player
    var size: CGFloat = 40
    /// Optional override for the circle colour (for example a career profile).
    var colorHex: String?

    private var tint: Color {
        Color(hex: colorHex ?? player.clubColorHex)
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(tint.opacity(0.18))
            Image(systemName: player.profileSymbolName)
                .font(.system(size: size * 0.46, weight: .semibold))
                .foregroundStyle(tint)
                .minimumScaleFactor(0.5)
        }
        .frame(width: size, height: size)
        .overlay(
            Circle().strokeBorder(tint, lineWidth: max(1, size * 0.03))
        )
        .accessibilityHidden(true)
    }
}
