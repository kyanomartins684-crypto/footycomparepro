//
//  ErrorBannerView.swift
//  FootyComparePro
//

import SwiftUI

/// Non-blocking banner for errors and success confirmations.
struct ErrorBannerView: View {

    enum Severity {
        case error
        case warning
        case success

        var color: Color {
            switch self {
            case .error: AppTheme.accentRed
            case .warning: AppTheme.accentOrange
            case .success: AppTheme.accentGreen
            }
        }

        var symbolName: String {
            switch self {
            case .error: "exclamationmark.triangle.fill"
            case .warning: "exclamationmark.circle.fill"
            case .success: "checkmark.circle.fill"
            }
        }
    }

    let message: String
    var severity: Severity = .error
    var onDismiss: (() -> Void)?

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: severity.symbolName)
                .foregroundStyle(severity.color)
                .accessibilityHidden(true)

            Text(message)
                .font(.callout.weight(.medium))
                .foregroundStyle(AppTheme.primaryText)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            if let onDismiss {
                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .buttonStyle(.plain)
                .platformHelp("Dismiss")
                .accessibilityLabel("Dismiss message")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(AppTheme.elevatedCardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(severity.color.opacity(0.55), lineWidth: 1.2)
        )

    }
}

#Preview {
    VStack(spacing: 16) {
        ErrorBannerView(message: "Something went wrong while saving.", severity: .error) {}
        ErrorBannerView(message: "Comparison saved successfully.", severity: .success) {}
    }
    .padding(40)
}