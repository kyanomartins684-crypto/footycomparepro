//
//  CareerViewModel.swift
//  FootyComparePro
//
//  Create My Player career mode. All matches, ratings, goals, assists,
//  awards and call-ups are simulated by the app and always labelled
//  "Simulated". Nothing here is real match data.
//

import Foundation
import Observation

@MainActor
@Observable
final class CareerViewModel {

    private let container: AppContainer

    private(set) var save: CareerSave?

    init(container: AppContainer) {
        self.container = container
        container.playerRepository.loadIfNeeded()
        self.save = GameSaveStore.load(CareerSave.self, name: "career")
    }

    // MARK: - Lookups

    var clubs: [Club] { container.playerRepository.clubs }

    func clubs(inLeague league: String) -> [Club] {
        clubs.filter { $0.league == league }
    }

    var playerNamesByClub: [String: [Player]] {
        Dictionary(grouping: container.playerRepository.bundledPlayers, by: \.club)
    }

    // MARK: - Start

    func startCareer(
        firstName: String,
        lastName: String,
        age: Int,
        position: PlayerPosition,
        nationality: String,
        nationalityFlag: String,
        symbolName: String,
        clubColorHex: String,
        attributes: CareerAttributes,
        club: Club,
        retireAge: Int = 35
    ) {
        let potential = min(99, max(attributes[.pace], attributes[.dribbling], attributes[.shooting]) + Int.random(in: 14...26))
        let profile = CareerProfile(
            firstName: firstName.trimmingCharacters(in: .whitespaces).isEmpty ? "New" : firstName,
            lastName: lastName.trimmingCharacters(in: .whitespaces).isEmpty ? "Player" : lastName,
            age: min(18, max(16, age)),
            position: position,
            nationality: nationality.isEmpty ? "Unknown" : nationality,
            nationalityFlag: nationalityFlag.isEmpty ? "🏳️" : nationalityFlag,
            symbolName: symbolName,
            clubColorHex: clubColorHex,
            potential: potential,
            attributes: attributes
        )
        save = CareerSave(
            profile: profile,
            retireAge: min(40, max(28, retireAge)),
            clubName: club.name,
            leagueName: club.league,
            seasonNumber: 1,
            trainingSessionsLeft: 10,
            matches: [],
            seasons: [],
            awards: [],
            nationalCaps: 0,
            offers: [],
            retired: false
        )
        persist()
    }

    // MARK: - Training

    func train(_ key: CareerAttributeKey) -> String? {
        guard var save, !save.retired, save.trainingSessionsLeft > 0 else { return nil }
        let gain = Int.random(in: 1...2)
        let before = save.profile.attributes[key]
        save.profile.attributes[key] = before + gain
        let after = save.profile.attributes[key]
        save.trainingSessionsLeft -= 1
        self.save = save
        persist()
        return "\(key.title) +\(after - before) (now \(after)). Training sessions left: \(save.trainingSessionsLeft)."
    }

    // MARK: - Matches (simulated)

    private var opponents: [Club] {
        guard let save else { return [] }
        return clubs(inLeague: save.leagueName).filter { $0.name != save.clubName }
    }

    func playNextMatch() {
        guard var save, !save.retired else { return }
        let opponentName = opponents.randomElement()?.name ?? "League Rival"
        let match = simulateMatch(profile: save.profile, season: save.seasonNumber, matchday: save.matches.count + 1, opponent: opponentName)
        save.matches.append(match)
        self.save = save
        persist()
    }

    func playFiveMatches() {
        for _ in 0..<5 {
            playNextMatch()
        }
    }

    private func simulateMatch(profile: CareerProfile, season: Int, matchday: Int, opponent: String) -> CareerMatch {
        let overall = profile.overall
        let minutes = Int.random(in: 62...90)
        let share = Double(minutes) / 90.0

        // Chance of a goal or assist depends on the position and attributes.
        let a = profile.attributes
        let goalChance: Double
        let assistChance: Double
        switch profile.position {
        case .striker: goalChance = 0.42; assistChance = 0.18
        case .leftWinger, .rightWinger, .attackingMidfielder: goalChance = 0.28; assistChance = 0.30
        case .centralMidfielder: goalChance = 0.16; assistChance = 0.28
        case .defensiveMidfielder: goalChance = 0.08; assistChance = 0.18
        case .centreBack, .leftBack, .rightBack: goalChance = 0.06; assistChance = 0.14
        case .goalkeeper: goalChance = 0.0; assistChance = 0.02
        }

        let shootingBoost = Double(a.shooting) / 100.0
        let creativeBoost = Double(a.dribbling + a.passing) / 200.0

        var goals = 0
        if Double.random(in: 0...1) < goalChance * share * (0.7 + shootingBoost) {
            goals = 1
            if Double.random(in: 0...1) < 0.16 * shootingBoost {
                goals += 1
            }
        }
        var assists = 0
        if Double.random(in: 0...1) < assistChance * share * (0.7 + creativeBoost) {
            assists = 1
        }

        // Match rating: starts from the player's level, moves with output.
        var rating = Double(overall) / 11.0 + Double.random(in: -0.9...0.9)
        rating += Double(goals) * 0.65 + Double(assists) * 0.45
        rating = min(10.0, max(4.0, rating))
        let rounded = (rating * 10).rounded() / 10

        return CareerMatch(
            season: season,
            matchday: matchday,
            opponent: opponent,
            rating: rounded,
            goals: goals,
            assists: assists,
            minutes: minutes
        )
    }

    // MARK: - Season end

    func finishSeason() {
        guard var save, !save.retired, !save.seasonMatches.isEmpty else { return }
        let season = save.seasonNumber
        let club = save.clubName
        var awards: [String] = []
        var callUp = false

        let avg = save.seasonAverageRating
        if avg >= 8.2 { awards.append("Player of the Season (simulated)") }
        if save.seasonGoals >= 20 && save.profile.position != .goalkeeper {
            awards.append("Top Scorer (simulated)")
        }
        if avg >= 7.8 && save.profile.age <= 21 {
            awards.append("Young Player of the Season (simulated)")
        }
        if save.profile.overall >= 80 && !save.awards.contains("National Team Call-Up (simulated)") {
            callUp = true
            awards.append("National Team Call-Up (simulated)")
            save.nationalCaps += Int.random(in: 1...4)
        }

        let overallBefore = save.profile.overall

        // Seasonal growth (simulated): young players improve toward their
        // potential, players in their prime change little, and older players
        // lose a little pace and physical. These are game values only.
        applySeasonGrowth(to: &save.profile)
        let overallAfter = save.profile.overall

        let summary = CareerSeasonSummary(
            seasonNumber: season,
            clubName: club,
            leagueName: save.leagueName,
            appearances: save.seasonMatches.count,
            goals: save.seasonGoals,
            assists: save.seasonAssists,
            averageRating: ((avg * 10).rounded()) / 10,
            awards: awards,
            nationalCallUp: callUp,
            overallBefore: overallBefore,
            overallAfter: overallAfter
        )
        save.seasons.append(summary)
        save.awards.append(contentsOf: awards)

        // Transfer offers: stronger players attract more interest.
        save.offers = []
        if save.profile.overall >= 68 {
            let pool = opponents.shuffled().prefix(Int.random(in: 1...2))
            for club in pool {
                let wage = Int(Double(save.profile.overall) * 900 + Double.random(in: 0...5000))
                save.offers.append(
                    TransferOffer(
                        clubName: club.name,
                        leagueName: club.league,
                        wageLabel: "£\(wage.formatted()) per week (simulated)"
                    )
                )
            }
        }

        // Age and retirement.
        save.profile.age += 1
        if save.profile.age > save.profile.potential && save.profile.age >= 30 {
            save.profile.potential = min(99, save.profile.potential + 1)
        }
        if save.profile.age >= save.retireAge {
            save.retired = true
        }
        save.seasonNumber = season + 1
        save.trainingSessionsLeft = 10
        self.save = save
        persist()
    }

    private func applySeasonGrowth(to profile: inout CareerProfile) {
        let age = profile.age
        let gap = profile.potential - profile.overall
        if age <= 23 && gap > 0 {
            // Young player: grow 1 point in 2 or 3 attributes toward potential.
            let keys = CareerAttributeKey.allCases.filter { key in
                key != .goalkeeping || profile.position == .goalkeeper
            }.shuffled()
            for key in keys.prefix(Int.random(in: 2...3)) {
                profile.attributes[key] += 1
            }
        } else if age <= 29 && gap > 0 {
            // Prime years: small chance of 1 point in one attribute.
            if Double.random(in: 0...1) < 0.45,
               let key = CareerAttributeKey.allCases.filter({ $0 != .goalkeeping || profile.position == .goalkeeper }).randomElement() {
                profile.attributes[key] += 1
            }
        } else if age >= 31 {
            // Older player: slight decline in pace and physical.
            let decline = Int.random(in: 1...2)
            profile.attributes[.pace] -= decline
            profile.attributes[.physical] -= decline
        }
        // Potential slowly follows strong growth so it never sits below overall.
        if profile.overall > profile.potential {
            profile.potential = min(99, profile.overall)
        }
    }

    func acceptOffer(_ offer: TransferOffer) {
        guard var save else { return }
        save.clubName = offer.clubName
        save.leagueName = offer.leagueName
        save.offers = []
        self.save = save
        persist()
    }

    func declineOffer(_ offer: TransferOffer) {
        guard var save else { return }
        save.offers.removeAll { $0.id == offer.id }
        self.save = save
        persist()
    }

    func retireNow() {
        guard var save else { return }
        save.retired = true
        save.offers = []
        self.save = save
        persist()
    }

    func deleteCareer() {
        save = nil
        GameSaveStore.delete(name: "career")
    }

    private func persist() {
        guard let save else { return }
        GameSaveStore.save(save, name: "career")
    }
}
