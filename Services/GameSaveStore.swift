//
//  GameSaveStore.swift
//  FootyComparePro
//
//  JSON file storage for Career and Manager saves. Files live in
//  Application Support/FootyComparePro so they survive app launches.
//

import Foundation

enum GameSaveStore {

    private static var directory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("FootyComparePro", isDirectory: true)
    }

    private static func url(for name: String) -> URL {
        directory.appendingPathComponent("\(name).json")
    }

    static func load<T: Decodable>(_ type: T.Type, name: String) -> T? {
        let file = url(for: name)
        guard let data = try? Data(contentsOf: file) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    @discardableResult
    static func save<T: Encodable>(_ value: T, name: String) -> Bool {
        let folder = directory
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(value)
            try data.write(to: url(for: name), options: .atomic)
            return true
        } catch {
            return false
        }
    }

    static func delete(name: String) {
        try? FileManager.default.removeItem(at: url(for: name))
    }
}
