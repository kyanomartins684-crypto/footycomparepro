//
//  String+Search.swift
//  FootyComparePro
//

import Foundation

extension String {

    /// Lowercased, diacritic-stripped, locale-stable form used for searching.
    /// "João" folds to "joao", so typing "joao" still finds him.
    var searchFolded: String {
        folding(options: [.caseInsensitive, .diacriticInsensitive],
                locale: Locale(identifier: "en_US_POSIX"))
            .lowercased()
    }

    /// Returns `true` when the receiver contains `query`, ignoring case and
    /// diacritics. An empty query always matches.
    func matchesSearch(_ query: String) -> Bool {
        query.searchFolded.isEmpty || searchFolded.contains(query.searchFolded)
    }
}