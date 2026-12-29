//
//  PlayerRadarChartView.swift
//  FootyComparePro
//

import SwiftUI

/// Radar chart of a player's six core attributes. Drawn with plain
/// SwiftUI paths so it redraws cheaply.
struct PlayerRadarChartView: View {

    let player: Player

    private var values: [(label: String, value: Int)] {
        player.primaryAttributes.map { ($0.key.displayName, $0.value) }
    }

    var body: some View {
        let points = values
        let color = AppTheme.color(for: player.overallRating)

        VStack(spacing: 8) {
            GeometryReader { geometry in
                let size = min(geometry.size.width, geometry.size.height)
                let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
                let radius = size / 2 - 26
                let count = max(points.count, 1)

                ZStack {
                    // Grid rings
                    ForEach(1...4, id: \.self) { ring in
                        RadarPolygon(count: count, radius: radius * CGFloat(ring) / 4.0, center: center)
                            .stroke(AppTheme.chartGridColor, lineWidth: 1)
                    }

                    // Axis spokes
                    ForEach(0..<count, id: \.self) { index in
                        Path { path in
                            path.move(to: center)
                            path.addLine(to: point(index: index, count: count, radius: radius, center: center))
                        }
                        .stroke(AppTheme.chartGridColor, lineWidth: 1)
                    }

                    // Player shape
                    RadarShape(values: points.map { Double($0.value) / 99.0 }, center: center, radius: radius)
                        .fill(color.opacity(0.28))
                    RadarShape(values: points.map { Double($0.value) / 99.0 }, center: center, radius: radius)
                        .stroke(color, lineWidth: 2)

                    // Labels
                    ForEach(0..<count, id: \.self) { index in
                        let p = point(index: index, count: count, radius: radius + 16, center: center)
                        Text(points[index].label)
                            .font(.caption2)
                            .foregroundStyle(AppTheme.secondaryText)
                            .position(p)
                    }
                }
            }
            .frame(height: 240)

            Text("\(player.displayName) — radar of the six core attributes")
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .cardSurface(cornerRadius: 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Radar chart for \(player.displayName)")
        .accessibilityValue(
            points.map { "\($0.label) \($0.value)" }.joined(separator: ", ")
        )
    }

    private func point(index: Int, count: Int, radius: CGFloat, center: CGPoint) -> CGPoint {
        let angle = (Double(index) / Double(count)) * 2 * Double.pi - Double.pi / 2
        return CGPoint(
            x: center.x + radius * CGFloat(cos(angle)),
            y: center.y + radius * CGFloat(sin(angle))
        )
    }
}

private struct RadarShape: Shape {

    let values: [Double]
    let center: CGPoint
    let radius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let count = max(values.count, 1)
        for (index, value) in values.enumerated() {
            let angle = (Double(index) / Double(count)) * 2 * Double.pi - Double.pi / 2
            let r = radius * CGFloat(min(max(value, 0), 1))
            let p = CGPoint(x: center.x + r * CGFloat(cos(angle)), y: center.y + r * CGFloat(sin(angle)))
            if index == 0 {
                path.move(to: p)
            } else {
                path.addLine(to: p)
            }
        }
        path.closeSubpath()
        return path
    }
}

private struct RadarPolygon: Shape {

    let count: Int
    let radius: CGFloat
    let center: CGPoint

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for index in 0..<max(count, 1) {
            let angle = (Double(index) / Double(max(count, 1))) * 2 * Double.pi - Double.pi / 2
            let p = CGPoint(x: center.x + radius * CGFloat(cos(angle)), y: center.y + radius * CGFloat(sin(angle)))
            if index == 0 {
                path.move(to: p)
            } else {
                path.addLine(to: p)
            }
        }
        path.closeSubpath()
        return path
    }
}
