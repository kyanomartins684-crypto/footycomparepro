//
//  CareerView.swift
//  FootyComparePro
//
//  Create My Player career mode. All results shown here are simulated.
//

import SwiftUI

struct CareerView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        ScrollView {
            let viewModel = container.careerViewModel
            VStack(alignment: .leading, spacing: 18) {
                header
                HonestNoteView(text: "Career mode is a game. Every match, rating, goal, assist, award and transfer offer is simulated by the app. None of it is real match data.")

                if let save = viewModel.save {
                    if save.retired {
                        CareerSummaryView(save: save)
                    } else {
                        CareerDashboardView(save: save)
                    }
                } else {
                    CareerCreationView()
                }
            }
            .padding(24)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Career")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                Text("Create My Player. Start at 16 to 18 and play season by season.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()
        }
    }
}

// MARK: - Creation

private struct CareerCreationView: View {

    @Environment(AppContainer.self) private var container

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var age = 16
    @State private var position: PlayerPosition = .centralMidfielder
    @State private var nationality = "Netherlands"
    @State private var flag = "🇳🇱"
    @State private var symbolName = "figure.run"
    @State private var colorHex = "#0E7AC4"
    @State private var retireAge = 35
    @State private var clubID: String = ""
    @State private var attributes = CareerAttributes()
    @State private var message: String?

    private let colors = ["#0E7AC4", "#1F9D55", "#C8102E", "#F2A900", "#6B4FBB", "#111827"]

    var body: some View {
        let viewModel = container.careerViewModel
        let clubs = viewModel.clubs

        VStack(alignment: .leading, spacing: 16) {
            CardPanel(title: "Player") {
                HStack(spacing: 12) {
                    TextField("First name", text: $firstName)
                    TextField("Last name", text: $lastName)
                }
                HStack(spacing: 12) {
                    Stepper("Age: \(age)", value: $age, in: 16...18)
                    Picker("Position", selection: $position) {
                        ForEach(PlayerPosition.allCases) { pos in
                            Text(pos.displayName).tag(pos)
                        }
                    }
                }
                HStack(spacing: 12) {
                    TextField("Nationality", text: $nationality)
                    TextField("Flag", text: $flag).frame(width: 80)
                    Picker("Look", selection: $symbolName) {
                        ForEach(Constants.profileSymbolChoices.prefix(8), id: \.self) { symbol in
                            Label(symbol, systemImage: symbol).tag(symbol)
                        }
                    }
                }
                HStack(spacing: 10) {
                    Text("Kit colour")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                    ForEach(colors, id: \.self) { hex in
                        Button {
                            colorHex = hex
                        } label: {
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 22, height: 22)
                                .overlay(
                                    Circle().strokeBorder(
                                        colorHex == hex ? AppTheme.primaryText : Color.clear,
                                        lineWidth: 2
                                    )
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Kit colour \(hex)")
                    }
                }
            }

            CardPanel(title: "Starting Attributes") {
                VStack(spacing: 6) {
                    ForEach(Array(CareerAttributeKey.allCases)) { key in
                        CareerAttributeSlider(key: key, attributes: $attributes)
                    }
                }
            }

            CardPanel(title: "Starting Club and Retirement") {
                HStack(spacing: 12) {
                    Picker("Starting Club", selection: $clubID) {
                        Text("Choose a club").tag("")
                        ForEach(clubs) { club in
                            Text("\(club.name) — \(club.league)").tag(club.id)
                        }
                    }
                    .frame(maxWidth: 420)
                    Stepper("Retire at: \(retireAge)", value: $retireAge, in: 30...40)
                }
            }

            if let message {
                Text(message)
                    .font(.callout)
                    .foregroundStyle(AppTheme.accentOrange)
            }

            Button {
                guard let club = clubs.first(where: { $0.id == clubID }) else {
                    message = "Pick a starting club first."
                    return
                }
                guard !firstName.trimmingCharacters(in: .whitespaces).isEmpty,
                      !lastName.trimmingCharacters(in: .whitespaces).isEmpty else {
                    message = "Enter a first and last name."
                    return
                }
                viewModel.startCareer(
                    firstName: firstName,
                    lastName: lastName,
                    age: age,
                    position: position,
                    nationality: nationality,
                    nationalityFlag: flag,
                    symbolName: symbolName,
                    clubColorHex: colorHex,
                    attributes: attributes,
                    club: club,
                    retireAge: retireAge
                )
            } label: {
                Label("Start Career", systemImage: "figure.soccer")
                    .frame(maxWidth: 240)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppTheme.accentGreen)
        }
    }
}

private struct CareerAttributeSlider: View {

    let key: CareerAttributeKey
    @Binding var attributes: CareerAttributes

    var body: some View {
        HStack(spacing: 10) {
            Text(key.title)
                .font(.callout)
                .foregroundStyle(AppTheme.primaryText)
                .frame(width: 110, alignment: .leading)
            Slider(
                value: Binding(
                    get: { Double(attributes[key]) },
                    set: { attributes[key] = Int($0.rounded()) }
                ),
                in: 1...99,
                step: 1
            )
            .tint(AppTheme.attributeColor(attributes[key]))
            Text("\(attributes[key])")
                .font(.callout.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(AppTheme.attributeColor(attributes[key]))
                .frame(width: 34, alignment: .trailing)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(key.title)
        .accessibilityValue("\(attributes[key])")
    }
}

// MARK: - Dashboard

private struct CareerDashboardView: View {

    @Environment(AppContainer.self) private var container

    let save: CareerSave

    @State private var trainingFocus: CareerAttributeKey = .pace
    @State private var message: String?

    var body: some View {
        let viewModel = container.careerViewModel
        VStack(alignment: .leading, spacing: 18) {
            playerCard

            HStack(alignment: .top, spacing: 16) {
                CardPanel(title: "Season \(save.seasonNumber) — \(save.clubName)") {
                    HStack(spacing: 12) {
                        CareerStat(title: "Apps", value: "\(save.seasonMatches.count)")
                        CareerStat(title: "Goals", value: "\(save.seasonGoals)")
                        CareerStat(title: "Assists", value: "\(save.seasonAssists)")
                        CareerStat(title: "Avg Rating", value: String(format: "%.1f", save.seasonAverageRating))
                        CareerStat(title: "Minutes", value: "\(save.seasonMinutes)")
                    }
                }
                CardPanel(title: "Training") {
                    HStack(spacing: 10) {
                        Picker("Focus", selection: $trainingFocus) {
                            ForEach(CareerAttributeKey.allCases) { key in
                                Text(key.title).tag(key)
                            }
                        }
                        .frame(width: 180)
                        Button("Train") {
                            message = viewModel.train(trainingFocus) ?? "No training sessions left this season."
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.accentBlue)
                        .disabled(save.trainingSessionsLeft == 0)
                    }
                    Text("Training sessions left: \(save.trainingSessionsLeft)")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                    if let message {
                        Text(message)
                            .font(.caption)
                            .foregroundStyle(AppTheme.accentGreen)
                    }
                }
            }

            CardPanel(title: "Matchday (simulated)") {
                HStack(spacing: 10) {
                    Button {
                        viewModel.playNextMatch()
                    } label: {
                        Label("Play Next Match", systemImage: "play.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.accentGreen)

                    Button {
                        viewModel.playFiveMatches()
                    } label: {
                        Label("Play 5 Matches", systemImage: "forward.fill")
                    }
                    .buttonStyle(.bordered)

                    Button {
                        if !save.seasonMatches.isEmpty {
                            viewModel.finishSeason()
                        } else {
                            message = "Play at least one match before ending the season."
                        }
                    } label: {
                        Label("End Season", systemImage: "flag.checkered")
                    }
                    .buttonStyle(.bordered)

                    Button(role: .destructive) {
                        viewModel.retireNow()
                    } label: {
                        Label("Retire Now", systemImage: "figure.walk")
                    }
                    .buttonStyle(.bordered)
                }

                if save.seasonMatches.isEmpty {
                    Text("No matches played this season yet.")
                        .font(.callout)
                        .foregroundStyle(AppTheme.secondaryText)
                } else {
                    VStack(spacing: 4) {
                        ForEach(save.seasonMatches.suffix(8).reversed()) { match in
                            HStack {
                                Text("vs \(match.opponent)")
                                    .font(.callout)
                                    .foregroundStyle(AppTheme.primaryText)
                                    .lineLimit(1)
                                Spacer()
                                Text("\(match.goals) G · \(match.assists) A · \(match.minutes)'")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                                RatingBadgeView(rating: Int(match.rating * 10), size: .small)
                                    .platformHelp(String(format: "Rating %.1f out of 10", match.rating))
                            }
                            .padding(.vertical, 3)
                        }
                    }
                }
            }

            if !save.offers.isEmpty {
                CardPanel(title: "Transfer Offers (simulated)") {
                    ForEach(save.offers) { offer in
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(offer.clubName)
                                    .font(.callout.weight(.semibold))
                                    .foregroundStyle(AppTheme.primaryText)
                                Text("\(offer.leagueName) · \(offer.wageLabel)")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Button("Accept") {
                                viewModel.acceptOffer(offer)
                            }
                            .buttonStyle(.borderedProminent)
                            Button("Decline") {
                                viewModel.declineOffer(offer)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
            }

            if !save.seasons.isEmpty {
                CardPanel(title: "Career Totals") {
                    CareerTotalsRow(save: save)
                }

                CareerSeasonHistoryPanel(seasons: save.seasons)
            }
        }
    }

    private var playerCard: some View {
        HStack(spacing: 18) {
            PlayerAvatarView(player: save.profile.asPlayer, size: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text(save.profile.displayName)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)
                Text("\(save.profile.nationalityFlag) \(save.profile.nationality) · \(save.profile.position.displayName) · Age \(save.profile.age)")
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
                Text("\(save.clubName) · \(save.leagueName)")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
            }
            Spacer()
            VStack(spacing: 2) {
                Text("\(save.profile.overall)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.attributeColor(save.profile.overall))
                Text("Overall")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            VStack(spacing: 2) {
                Text("\(save.profile.potential)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.secondaryText)
                Text("Potential")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .padding(18)
        .cardSurface(cornerRadius: 16)
    }
}

// MARK: - Summary

private struct CareerSummaryView: View {

    @Environment(AppContainer.self) private var container

    let save: CareerSave

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            CardPanel(title: "Career Summary — \(save.profile.displayName)") {
                Text("Retired at age \(save.profile.age). Seasons played: \(save.seasons.count).")
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)
                CareerTotalsRow(save: save)
                if !save.awards.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Awards (simulated)")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(AppTheme.primaryText)
                        ForEach(Array(Set(save.awards)).sorted(), id: \.self) { award in
                            Label(award, systemImage: "trophy.fill")
                                .font(.caption)
                                .foregroundStyle(AppTheme.accentGold)
                        }
                    }
                }
                if save.nationalCaps > 0 {
                    Text("National team caps (simulated): \(save.nationalCaps)")
                        .font(.callout)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Button(role: .destructive) {
                    container.careerViewModel.deleteCareer()
                } label: {
                    Label("Start New Career", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.bordered)
            }

            if !save.seasons.isEmpty {
                CareerSeasonHistoryPanel(seasons: save.seasons)
            }
        }
    }
}

/// Season-by-season history with overall growth (simulated).
private struct CareerSeasonHistoryPanel: View {
    let seasons: [CareerSeasonSummary]

    var body: some View {
        CardPanel(title: "Season by Season") {
            VStack(spacing: 6) {
                ForEach(seasons) { season in
                    HStack(spacing: 8) {
                        Text("S\(season.seasonNumber) · \(season.clubName)")
                            .font(.callout)
                            .foregroundStyle(AppTheme.primaryText)
                            .lineLimit(1)
                        Spacer()
                        if let before = season.overallBefore, let after = season.overallAfter {
                            Text("OVR \(before) → \(after)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(after >= before ? AppTheme.accentGreen : AppTheme.accentOrange)
                                .lineLimit(1)
                                .platformHelp("Overall rating at the start and end of the season (simulated).")
                        }
                        Text("\(season.appearances) apps · \(season.goals) G · \(season.assists) A · \(String(format: "%.1f", season.averageRating))")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)
                    }
                    if !season.awards.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "trophy.fill")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.accentGold)
                            Text(season.awards.joined(separator: " · "))
                                .font(.caption2)
                                .foregroundStyle(AppTheme.secondaryText)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
    }
}

// MARK: - Shared pieces

private struct CareerStat: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.title2.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(AppTheme.primaryText)
                .lineLimit(1)
            Text(title)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct CareerTotalsRow: View {
    let save: CareerSave

    var body: some View {
        HStack(spacing: 12) {
            CareerStat(title: "Appearances", value: "\(save.totalAppearances)")
            CareerStat(title: "Goals", value: "\(save.totalGoals)")
            CareerStat(title: "Assists", value: "\(save.totalAssists)")
            CareerStat(title: "Minutes", value: "\(save.totalMinutes)")
            CareerStat(title: "Avg Rating", value: String(format: "%.1f", save.careerAverageRating))
        }
    }
}

/// Panel wrapper used by Career and Manager screens.
struct CardPanel<Content: View>: View {

    let title: String
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
                .lineLimit(1)
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(cornerRadius: 16)
    }
}

private extension CareerProfile {
    /// Small Player copy used only to draw the player icon from the image cache.
    var asPlayer: Player {
        Player(
            id: "career-self",
            firstName: firstName,
            lastName: lastName,
            age: age,
            nationality: nationality,
            nationalityFlagEmoji: nationalityFlag,
            club: "",
            league: "",
            position: position,
            secondaryPosition: nil,
            shirtNumber: 0,
            clubColorHex: clubColorHex,
            overallRating: overall,
            potentialRating: potential,
            pace: attributes.pace,
            shooting: attributes.shooting,
            passing: attributes.passing,
            dribbling: attributes.dribbling,
            defending: attributes.defending,
            physical: attributes.physical,
            goalkeeping: attributes.goalkeeping,
            heightCentimeters: 175,
            weightKilograms: 70,
            preferredFoot: "Right",
            profileSymbolName: symbolName,
            biography: "",
            isFeatured: false,
            marketValueLabel: "",
            contractStatus: "",
            playStyleTags: [],
            strengths: [],
            weaknesses: []
        )
    }
}
