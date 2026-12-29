//
//  MainWindowView.swift
//  FootyComparePro
//

import SwiftUI

/// The main window: sidebar navigation, per-section content, toolbar,
/// inspector, global sheets and banners.
struct MainWindowView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var appState = container.appState

        let appStateSnapshot = container.appState.snapshot()

        NavigationSplitView {
            SidebarView()
        } detail: {
            ZStack {
                AppTheme.appBackground.ignoresSafeArea()
                sectionContent
            }
            .toolbar {
                ToolbarView()
            }
            .filterInspector(isPresented: $appState.showFiltersInspector)
        }
        .platformSplitViewStyle()
        .platformMinWindowSize(
            width: Constants.minimumWindowSize.width,
            height: Constants.minimumWindowSize.height
        )
        .preferredColorScheme(appearance)
        .tint(AppTheme.accentColor(named: container.settingsService.accentColorName))
        .sheet(item: $appState.profileRequest) { request in
            PlayerDetailView(playerID: request.playerID)
        }
        .sheet(isPresented: $appState.isShowingPaywall) {
            PaywallView()
        }
        .sheet(isPresented: $appState.isCreatingCustomPlayer) {
            PlayerEditorView(player: nil)
        }
        .sheet(item: $appState.editingPlayer) { player in
            PlayerEditorView(player: player)
        }
        .sheet(isPresented: $appState.isShowingTutorial) {
            TutorialView()
        }
        .overlay(alignment: .top) {
            if let message = appState.bannerMessage {
                ErrorBannerView(message: message, severity: .success) {
                    appState.dismissBanner()
                }
                .padding(.top, 14)
                .padding(.horizontal, 24)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.22), value: appState.bannerMessage)
        .overlay {
            GlobalShortcutHandler()
        }
        .onAppear {
            container.bootstrap()
            if !container.settingsService.tutorialSeen {
                container.appState.isShowingTutorial = true
            }
        }
    }

    // MARK: - Section content

    @ViewBuilder
    private var sectionContent: some View {
        switch container.appState.selectedSection {
        case .home:
            HomeView()
        case .compare:
            CompareView()
        case .teamCompare:
            TeamCompareView()
        case .favorites:
            FavoritesView()
        case .squadBuilder:
            SquadBuilderView()
        case .customPlayers:
            CustomPlayersView()
        case .career:
            CareerView()
        case .manager:
            ManagerView()
        case .savedComparisons:
            SavedComparisonsView()
        case .about:
            AboutView()
        case .settings:
            SettingsView()
        }
    }

    /// Maps the saved appearance setting to a SwiftUI color scheme.
    private var appearance: ColorScheme? {
        switch container.settingsService.appearance {
        case "light": .light
        case "dark": .dark
        default: nil
        }
    }
}

/// Invisible buttons that register global keyboard shortcuts.
/// (Command+F for search is handled inside ToolbarView so it can focus the
/// search field; Command+, opens Settings natively via the Settings scene.)
private struct GlobalShortcutHandler: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        ZStack {
            Color.clear.frame(width: 1, height: 1).opacity(0)

            Button {
                container.appState.selectedSection = .compare
            } label: {
                EmptyView()
            }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .opacity(0)
            .accessibilityHidden(true)

            Button {
                if container.subscriptionManager.isPremium {
                    container.appState.isCreatingCustomPlayer = true
                } else {
                    container.appState.isShowingPaywall = true
                }
            } label: {
                EmptyView()
            }
            .keyboardShortcut("n", modifiers: .command)
            .opacity(0)
            .accessibilityHidden(true)

            Button {
                container.compareViewModel.saveCurrentComparison()
            } label: {
                EmptyView()
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])
            .opacity(0)
            .accessibilityHidden(true)

            Button {
                container.homeViewModel.exportSelectedPlayer()
            } label: {
                EmptyView()
            }
            .keyboardShortcut("e", modifiers: .command)
            .opacity(0)
            .accessibilityHidden(true)
        }
        .frame(width: 1, height: 1)
        .allowsHitTesting(false)
    }
}