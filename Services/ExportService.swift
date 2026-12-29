//
//  ExportService.swift
//  FootyComparePro
//

#if canImport(AppKit)
import AppKit
#endif
import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// Errors produced while exporting data.
enum ExportError: LocalizedError {
    case writeFailed(Error)
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .writeFailed(let error):
            "The export could not be written: \(error.localizedDescription)"
        case .encodingFailed:
            "The export could not be encoded as text."
        }
    }

    var recoverySuggestion: String? {
        "Choose another location and try again."
    }
}

/// A file document used with SwiftUI's `.fileExporter`.
struct ExportDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText, .commaSeparatedText, .text] }

    var content: String

    init(content: String) {
        self.content = content
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              let text = String(data: data, encoding: .utf8) else {
            throw ExportError.encodingFailed
        }
        content = text
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        try makeFileWrapper()
    }

    /// Builds the file wrapper for the current content.
    func makeFileWrapper() throws -> FileWrapper {
        guard let data = content.data(using: .utf8) else {
            throw ExportError.encodingFailed
        }
        return FileWrapper(regularFileWithContents: data)
    }
}

/// Generates text and CSV exports from real app data.
enum ExportService {

    // MARK: - Player summary (text)

    static func playerSummaryText(_ player: Player) -> String {
        """
        Player: \(player.displayName)
        Club: \(player.club)
        Position: \(player.position.displayName)
        Overall Rating: \(player.overallRating)
        Potential: \(player.potentialRating)
        Pace: \(player.pace)
        Shooting: \(player.shooting)
        Passing: \(player.passing)
        Dribbling: \(player.dribbling)
        Defending: \(player.defending)
        Physical: \(player.physical)
        Goalkeeping: \(player.goalkeeping)
        Age: \(player.age)
        Nationality: \(player.nationalityFlagEmoji) \(player.nationality)
        Height: \(player.formattedHeight)
        Weight: \(player.formattedWeight)
        Preferred Foot: \(player.preferredFoot)
        Market Value: \(player.marketValueLabel)
        Contract Until: \(player.contractStatus)
        Play Styles: \(player.playStyleTags.joined(separator: ", "))
        Strengths: \(player.strengths.joined(separator: ", "))
        Weaknesses: \(player.weaknesses.joined(separator: ", "))

        Biography: \(player.biography)
        """
    }

    // MARK: - Player CSV

    static let playerCSVHeader = "Name,Club,League,Position,Age,Overall,Potential,Pace,Shooting,Passing,Dribbling,Defending,Physical,Goalkeeping,Nationality,Height (cm),Weight (kg),Preferred Foot"

    static func playersCSV(_ players: [Player]) -> String {
        var lines = [playerCSVHeader]
        lines += players.map { player in
            [
                csvField(player.displayName),
                csvField(player.club),
                csvField(player.league),
                csvField(player.position.displayName),
                String(player.age),
                String(player.overallRating),
                String(player.potentialRating),
                String(player.pace),
                String(player.shooting),
                String(player.passing),
                String(player.dribbling),
                String(player.defending),
                String(player.physical),
                String(player.goalkeeping),
                csvField(player.nationality),
                String(player.heightCentimeters),
                String(player.weightKilograms),
                csvField(player.preferredFoot)
            ].joined(separator: ",")
        }
        return lines.joined(separator: "\n")
    }

    // MARK: - Comparison report (text)

    static func comparisonTextReport(_ result: ComparisonResult) -> String {
        let a = result.playerA
        let b = result.playerB
        var lines: [String] = []
        lines.append("COMPARISON REPORT — FootyCompare Pro")
        lines.append("Generated: \(Date().mediumFormatted)")
        lines.append("")
        lines.append("Player A: \(a.displayName) (\(a.club), \(a.overallRating) OVR)")
        lines.append("Player B: \(b.displayName) (\(b.club), \(b.overallRating) OVR)")
        lines.append("")
        lines.append("Result: \(result.winner.title)")
        lines.append("Score: \(a.displayName) \(result.scoreA.oneDecimalString) — \(result.scoreB.oneDecimalString) \(b.displayName)")
        lines.append("Difference: \(result.scoreDifference.oneDecimalString)")
        lines.append("")
        lines.append("Method: \(result.algorithmDescription)")
        lines.append("")
        lines.append("Attribute breakdown:")
        lines.append(padded("Attribute", to: 16) + padded("A", to: 4) + "B")
        for row in result.rows {
            lines.append(padded(row.attributeName, to: 16) + padded(String(row.valueA), to: 4) + String(row.valueB))
        }
        lines.append("")
        lines.append("Analysis: \(result.insight)")
        return lines.joined(separator: "\n")
    }

    // MARK: - Comparison CSV

    static func comparisonCSV(_ result: ComparisonResult) -> String {
        var lines = ["Attribute,\(csvField(result.playerA.displayName)),\(csvField(result.playerB.displayName)),Difference,Leader"]
        for row in result.rows {
            let leader: String
            switch row.leader {
            case .playerA: leader = result.playerA.displayName
            case .playerB: leader = result.playerB.displayName
            case .tie: leader = "Tie"
            }
            lines.append("\(csvField(row.attributeName)),\(row.valueA),\(row.valueB),\(row.difference),\(csvField(leader))")
        }
        lines.append("")
        lines.append("Analysis Score,\(result.scoreA.oneDecimalString),\(result.scoreB.oneDecimalString),\(result.scoreDifference.oneDecimalString),")
        lines.append("Winner,,,\(csvField(result.winner.title)),")
        return lines.joined(separator: "\n")
    }

    // MARK: - Squad summary (text)

    static func squadSummaryText(name: String, formation: Formation, players: [Player]) -> String {
        var lines: [String] = []
        lines.append("SQUAD SUMMARY — \(name)")
        lines.append("Formation: \(formation.rawValue)")
        lines.append("Players: \(players.count)")
        if !players.isEmpty {
            let average = Double(players.map(\.overallRating).reduce(0, +)) / Double(players.count)
            lines.append("Average Overall: \(average.oneDecimalString)")
        }
        lines.append("")
        for player in players {
            lines.append("\(player.positionAbbreviation)  \(player.displayName) — \(player.club) — \(player.overallRating) OVR")
        }
        return lines.joined(separator: "\n")
    }

    // MARK: - Text helpers

    /// Left-pads text with spaces to a minimum width.
    static func padded(_ text: String, to width: Int) -> String {
        guard text.count < width else { return text }
        return text + String(repeating: " ", count: width - text.count)
    }

    // MARK: - CSV field escaping

    /// Quotes and escapes a single CSV field.
    static func csvField(_ value: String) -> String {
        let needsQuoting = value.contains(",") || value.contains("\"") || value.contains("\n")
        guard needsQuoting else { return value }
        return "\"\(value.replacingOccurrences(of: "\"", with: "\"\""))\""
    }

    // MARK: - Save panel (context menus)

    /// Presents an NSSavePanel and writes the content to the user-chosen file.
    /// Sandbox-safe: the user picks the location explicitly.
    @MainActor
    static func presentSavePanel(
        content: String,
        defaultName: String,
        isCSV: Bool,
        onError: ((ExportError) -> Void)? = nil
    ) {
        #if os(macOS)
        let panel = NSSavePanel()
        panel.nameFieldStringValue = defaultName
        panel.canCreateDirectories = true
        panel.allowedContentTypes = [isCSV ? .commaSeparatedText : .plainText]
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                try content.write(to: url, atomically: true, encoding: .utf8)
            } catch {
                onError?(.writeFailed(error))
            }
        }
        #else
        // iPhone and iPad export through the SwiftUI file exporter.
        _ = (content, defaultName, isCSV, onError)
        #endif
    }
}