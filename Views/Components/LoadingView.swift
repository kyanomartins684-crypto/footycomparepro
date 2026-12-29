//
//  LoadingView.swift
//  FootyComparePro
//

import SwiftUI

/// Loading skeleton: grey placeholder cards instead of a spinner.
struct LoadingView: View {

    var title: String = "Loading…"

    @State private var isPulsing = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ProgressView()
                    .controlSize(.small)
                Text(title)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .accessibilityLabel(title)

            ForEach(0..<3, id: \.self) { index in
                SkeletonRow(widthFactor: index == 1 ? 0.72 : 0.92)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .opacity(isPulsing ? 0.55 : 1.0)
        .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: isPulsing)
        .onAppear { isPulsing = true }
        .accessibilityElement(children: .combine)
    }
}

/// One skeleton bar, used in loading states and card placeholders.
struct SkeletonRow: View {

    var widthFactor: CGFloat = 0.9

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 12) {
                Circle()
                    .fill(AppTheme.separatorColor.opacity(0.35))
                    .frame(width: 34, height: 34)
                VStack(alignment: .leading, spacing: 7) {
                    Capsule()
                        .fill(AppTheme.separatorColor.opacity(0.35))
                        .frame(width: geometry.size.width * widthFactor * 0.45, height: 10)
                    Capsule()
                        .fill(AppTheme.separatorColor.opacity(0.22))
                        .frame(width: geometry.size.width * widthFactor * 0.75, height: 8)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface(cornerRadius: 12)
        }
        .frame(height: 62)
    }
}

#Preview {
    LoadingView(title: "Loading player database…")
        .frame(width: 400, height: 300)
        .background(AppTheme.appBackground)
}
