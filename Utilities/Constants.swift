//
//  Constants.swift
//  FootyComparePro
//

import CoreGraphics

enum Constants {

    // MARK: - Identity

    static let appName = "FootyCompare Pro"
    static let appTagline = "Discover. Compare. Build your football vision."
    static let appDescription = """
    FootyCompare Pro is a desktop football discovery, scouting, comparison and \
    squad-planning tool. Browse player attributes, compare players head to head, \
    save favorites, build custom squads, create your own players and analyze \
    statistics visually — completely offline.
    """
    static let copyrightText = "© 2026 Kyano Martins Guddens. All rights reserved."
    static let developerName = "Kyano Martins Guddens"
    static let developerAddress = "Hengelo Straat 116, Almere, Netherlands"
    static let supportEmail = "kyanomartins684@gmail.com"
    static let legalLastUpdated = "22 December 2026"

    // Hosted legal pages. The full policy and terms are also available in the
    // app (Settings > About). Set these to real public URLs before App Store
    // submission; Apple asks for a hosted privacy policy link.
    static let privacyPolicyURLString = ""
    static let termsOfUseURLString = ""

    // MARK: - Free tier limits

    static let freeComparisonDailyLimit = 5
    static let freeSavedComparisonsLimit = 3
    static let freeSquadLimit = 1

    // MARK: - Window

    static let minimumWindowSize = CGSize(width: 1200, height: 760)

    // MARK: - Profile icon choices for custom players

    static let profileSymbolChoices: [String] = [
        "figure.run",
        "figure.soccer",
        "figure.american.football",
        "figure.tennis",
        "figure.basketball",
        "figure.boxing",
        "figure.hiking",
        "figure.wave",
        "person.crop.circle.fill",
        "person.crop.circle",
        "person.fill",
        "star.circle.fill",
        "bolt.circle.fill",
        "shield.lefthalf.filled",
        "crown.fill",
        "medal.fill"
    ]

    // MARK: - Accent color names (used by Appearance settings)

    static let accentColorChoices = ["blue", "green", "gold", "purple", "orange", "red"]

    // MARK: - App Store review thresholds (completed comparisons)

    static let reviewPromptThresholds = [5, 25, 50]
}