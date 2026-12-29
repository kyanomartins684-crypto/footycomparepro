//
//  FilterSidebarView.swift
//  FootyComparePro
//

import SwiftUI

/// Inspector panel with collapsible player filters.
struct FilterSidebarView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var viewModel = container.homeViewModel

        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Filters")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Button("Reset") {
                    viewModel.clearFilters()
                }
                .disabled(!viewModel.hasActiveFilters)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    filterSection("Position") {
                        Picker("Position", selection: $viewModel.filterPosition) {
                            Text("Any").tag(PlayerPosition?.none)
                            ForEach(PlayerPosition.allCases) { position in
                                Text(position.displayName).tag(PlayerPosition?.some(position))
                            }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    filterSection("League") {
                        Picker("League", selection: $viewModel.filterLeagueName) {
                            Text("Any").tag(String?.none)
                            ForEach(viewModel.availableLeagues, id: \.self) { league in
                                Text(league).tag(String?.some(league))
                            }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    filterSection("Club") {
                        Picker("Club", selection: $viewModel.filterClubName) {
                            Text("Any").tag(String?.none)
                            ForEach(viewModel.availableClubs, id: \.self) { club in
                                Text(club).tag(String?.some(club))
                            }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    filterSection("Nationality") {
                        Picker("Nationality", selection: $viewModel.filterNationality) {
                            Text("Any").tag(String?.none)
                            ForEach(viewModel.availableNationalities, id: \.self) { nationality in
                                Text(nationality).tag(String?.some(nationality))
                            }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    filterSection("Age Range") {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("\(Int(viewModel.filterAgeLower))")
                                Spacer()
                                Text("\(Int(viewModel.filterAgeUpper))")
                            }
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)

                            Slider(value: $viewModel.filterAgeLower, in: 17...37, step: 1) {
                                Text("Minimum age")
                            }
                            Slider(value: $viewModel.filterAgeUpper, in: 17...37, step: 1) {
                                Text("Maximum age")
                            }
                        }
                    }

                    filterSection("Overall Rating") {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("\(Int(viewModel.filterOverallLower))")
                                Spacer()
                                Text("\(Int(viewModel.filterOverallUpper))")
                            }
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)

                            Slider(value: $viewModel.filterOverallLower, in: 45...99, step: 1) {
                                Text("Minimum overall")
                            }
                            Slider(value: $viewModel.filterOverallUpper, in: 45...99, step: 1) {
                                Text("Maximum overall")
                            }
                        }
                    }

                    filterSection("Quick Toggles") {
                        Toggle("Only Favorites", isOn: $viewModel.favoritesOnly)
                        Toggle("Only Featured", isOn: $viewModel.featuredOnly)
                    }

                    if viewModel.hasActiveFilters {
                        Button(role: .destructive) {
                            viewModel.clearFilters()
                        } label: {
                            Label("Clear All Filters", systemImage: "xmark.circle")
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding(16)
        .frame(minWidth: 260, idealWidth: 280)
        .background(AppTheme.appBackground)
        .accessibilityLabel("Player filters")
    }

    private func filterSection(_ title: String, @ViewBuilder content: @escaping () -> some View) -> some View {
        DisclosureGroup {
            content()
                .padding(.top, 8)
        } label: {
            Text(title)
                .font(.callout.weight(.semibold))
                .foregroundStyle(AppTheme.primaryText)
        }
        .tint(AppTheme.accentBlue)
    }
}

#Preview {
    FilterSidebarView()
        .frame(width: 300, height: 700)
}