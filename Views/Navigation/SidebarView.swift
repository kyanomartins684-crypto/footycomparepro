//
//  SidebarView.swift
//  FootyComparePro
//

import SwiftUI

/// The left navigation sidebar with the app logo, sections and Go Pro button.
struct SidebarView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var appState = container.appState

        VStack(spacing: 0) {
            // App logo + title
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accentBlue, AppTheme.accentBlue.opacity(0.65)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: "crown.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(width: 34, height: 34)

                VStack(alignment: .leading, spacing: 1) {
                    Text(Constants.appName)
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    Text("Desktop Scouting")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            VStack(alignment: .leading, spacing: 2) {
                Text("CLUB")
                    .font(.caption2.weight(.bold))
                    .tracking(0.8)
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.horizontal, 10)
                    .padding(.top, 6)
                ForEach(SidebarSection.primarySections) { section in
                    sidebarRow(section)
                }

                Text("TOOLS")
                    .font(.caption2.weight(.bold))
                    .tracking(0.8)
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.horizontal, 10)
                    .padding(.top, 12)
                ForEach(SidebarSection.secondarySections) { section in
                    sidebarRow(section)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.top, 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            // Footer
            VStack(spacing: 10) {
                if !container.subscriptionManager.isPremium {
                    Button {
                        appState.isShowingPaywall = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "crown.fill")
                            Text("Go Pro")
                        }
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(Color(red: 0.12, green: 0.09, blue: 0.02))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(AppTheme.accentGold)
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .platformHelp("Unlock unlimited comparisons, squads, custom players and exports")
                } else {
                    HStack {
                        PremiumBadgeView(compact: true)
                        Spacer()
                    }
                }

                Text("Version \(AppInfo.versionString)")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .padding(12)
        }
        .background(AppTheme.sidebarBackground)
        .frame(minWidth: 210, idealWidth: 230)
    }

    @ViewBuilder
    private func sidebarRow(_ section: SidebarSection) -> some View {
        @Bindable var appState = container.appState
        SidebarRowView(
            section: section,
            isSelected: appState.selectedSection == section,
            badgeCount: section == .favorites ? container.favoritesService.count : 0
        ) {
            appState.selectedSection = section
        }
    }
}

/// One clickable row in the sidebar navigation.
private struct SidebarRowView: View {

    let section: SidebarSection
    let isSelected: Bool
    let badgeCount: Int
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: section.symbolName)
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: 20)
                    .foregroundStyle(isSelected ? Color.white : AppTheme.accentBlue)

                Text(section.title)
                    .font(.callout.weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color.white : AppTheme.primaryText)

                Spacer(minLength: 4)

                if badgeCount > 0 {
                    Text("\(badgeCount)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(isSelected ? Color.white : AppTheme.secondaryText)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(
                            Capsule().fill(
                                isSelected ? Color.white.opacity(0.25) : AppTheme.separatorColor
                            )
                        )
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(
                        isSelected
                            ? AppTheme.accentBlue
                            : (isHovering ? AppTheme.accentBlue.opacity(0.12) : Color.clear)
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .accessibilityLabel(section.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Reads version/build info from the bundle (fallbacks for command-line runs).
enum AppInfo {
    static var versionString: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    SidebarView()
        .frame(width: 230, height: 600)
}