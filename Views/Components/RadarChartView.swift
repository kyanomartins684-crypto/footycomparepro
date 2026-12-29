//
//  RadarChartView.swift
//  FootyComparePro
//
//  Reusable radar chart. One or two series share the same axes, so two
//  players or two teams can be compared in one picture.
//

import SwiftUI

struct RadarSeries: Identifiable {
    let id: String
    let label: String
    let color: Color
    /// Values from 0 to 1, one per axis.
    let values: [Double]
}

struct RadarChartView: View {

    let axisLabels: [String]
    let series: [RadarSeries]
    var height: CGFloat = 260

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geometry in
                let size = min(geometry.size.width, geometry.size.height)
                let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
                let radius = max(10, size / 2 - 28)
                let count = max(axisLabels.count, 1)

                ZStack {
                    ForEach(1...4, id: \.self) { ring in
                        RadarChartPolygon(
                            count: count,
                            radius: radius * CGFloat(ring) / 4.0,
                            center: center
                        )
                        .stroke(AppTheme.chartGridColor, lineWidth: 1)
                    }

                    ForEach(0..<count, id: \.self) { index in
                        Path { path in
                            path.move(to: center)
                            path.addLine(to: point(index: index, count: count, radius: radius, center: center))
                        }
                        .stroke(AppTheme.chartGridColor, lineWidth: 1)
                    }

                    ForEach(series) { item in
                        RadarChartShape(values: item.values, center: center, radius: radius)
                            .fill(item.color.opacity(0.18))
                        RadarChartShape(values: item.values, center: center, radius: radius)
                            .stroke(item.color, lineWidth: 2)
                    }

                    ForEach(0..<count, id: \.self) { index in
                        let p = point(index: index, count: count, radius: radius + 18, center: center)
                        Text(axisLabels[index])
                            .font(.caption2)
                            .foregroundStyle(AppTheme.secondaryText)
                            .position(p)
                    }
                }
            }
            .frame(height: height)

            if series.count > 1 {
                HStack(spacing: 16) {
                    ForEach(series) { item in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(item.color)
                                .frame(width: 9, height: 9)
                            Text(item.label)
                                .font(.caption)
                                .foregroundStyle(AppTheme.primaryText)
                                .lineLimit(1)
                        }
                    }
                }
            }
        }
    }

    private func point(index: Int, count: Int, radius: CGFloat, center: CGPoint) -> CGPoint {
        let angle = (Double(index) / Double(count)) * 2 * Double.pi - Double.pi / 2
        return CGPoint(
            x: center.x + radius * CGFloat(cos(angle)),
            y: center.y + radius * CGFloat(sin(angle))
        )
    }
}

private struct RadarChartShape: Shape {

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

private struct RadarChartPolygon: Shape {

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
