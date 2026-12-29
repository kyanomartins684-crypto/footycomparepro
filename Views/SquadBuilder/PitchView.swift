//
//  PitchView.swift
//  FootyComparePro
//

import SwiftUI

/// A football pitch drawn entirely with SwiftUI shapes and gradients, with
/// formation slots positioned on it. No copyrighted images.
struct PitchView: View {

    let slots: [SquadSlot]
    let playerProvider: (String) -> Player?
    let selectedSlotID: String?
    let onSelectSlot: (SquadSlot) -> Void
    let onRemovePlayer: (SquadSlot) -> Void
    let onDropPlayer: (String, SquadSlot) -> Void

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let padding: CGFloat = 46

            ZStack {
                pitchSurface
                pitchLines(in: size, padding: padding)

                ForEach(slots) { slot in
                    let point = position(of: slot, in: size, padding: padding)
                    SquadSlotView(
                        slot: slot,
                        player: playerProvider(slot.id),
                        isSelected: slot.id == selectedSlotID,
                        onSelect: { onSelectSlot(slot) },
                        onRemove: { onRemovePlayer(slot) },
                        onDrop: { playerID in onDropPlayer(playerID, slot) }
                    )
                    .position(point)
                }
            }
            .aspectRatio(0.68, contentMode: .fit)
            .frame(width: size.width, height: size.height, alignment: .center)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Pitch with formation slots")
    }

    // MARK: - Pitch drawing

    private var pitchSurface: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 0.10, green: 0.42, blue: 0.24),
                        Color(red: 0.06, green: 0.30, blue: 0.17)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(.white.opacity(0.35), lineWidth: 2)
            )

    }

    private func pitchLines(in size: CGSize, padding: CGFloat) -> some View {
        let field = CGRect(
            x: padding,
            y: padding,
            width: size.width - padding * 2,
            height: size.height - padding * 2
        )
        let lineColor = Color.white.opacity(0.4)
        let lineWidth: CGFloat = 1.6

        return ZStack {
            // Center line
            Path { path in
                path.move(to: CGPoint(x: field.midX, y: field.minY))
                path.addLine(to: CGPoint(x: field.midX, y: field.maxY))
            }
            .stroke(lineColor, lineWidth: lineWidth)

            // Center circle
            Circle()
                .stroke(lineColor, lineWidth: lineWidth)
                .frame(width: field.height * 0.24)
                .position(x: field.midX, y: field.midY)

            // Center spot
            Circle()
                .fill(lineColor)
                .frame(width: 4, height: 4)
                .position(x: field.midX, y: field.midY)

            // Penalty areas
            penaltyBox(in: field, top: true, lineColor: lineColor, lineWidth: lineWidth)
            penaltyBox(in: field, top: false, lineColor: lineColor, lineWidth: lineWidth)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func penaltyBox(
        in field: CGRect,
        top: Bool,
        lineColor: Color,
        lineWidth: CGFloat
    ) -> some View {
        let boxWidth = field.width * 0.48
        let boxHeight = field.height * 0.16
        let y = top ? field.minY : field.maxY - boxHeight

        return RoundedRectangle(cornerRadius: 2)
            .stroke(lineColor, lineWidth: lineWidth)
            .frame(width: boxWidth, height: boxHeight)
            .position(x: field.midX, y: y + boxHeight / 2)
    }

    // MARK: - Slot positioning

    /// Maps a slot's relative coordinates onto the field area.
    private func position(of slot: SquadSlot, in size: CGSize, padding: CGFloat) -> CGPoint {
        let field = CGRect(
            x: padding,
            y: padding,
            width: size.width - padding * 2,
            height: size.height - padding * 2
        )
        return CGPoint(
            x: field.minX + field.width * slot.x,
            y: field.minY + field.height * slot.y
        )
    }
}

#Preview {
    PitchView(
        slots: Formation.f433.slots,
        playerProvider: { _ in nil },
        selectedSlotID: nil,
        onSelectSlot: { _ in },
        onRemovePlayer: { _ in },
        onDropPlayer: { _, _ in }
    )
    .frame(width: 420, height: 620)
    .padding(40)
}