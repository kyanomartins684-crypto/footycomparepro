//
//  PlayerProfileImageView.swift
//  FootyComparePro
//

import SwiftUI

/// A sized player profile image. Shared by macOS, iPhone and iPad.
struct PlayerProfileImageView: View {

    let player: Player
    let size: CGSize

    var body: some View {
        PlayerAvatarView(player: player, size: min(size.width, size.height))
            .frame(width: size.width, height: size.height)
    }
}
