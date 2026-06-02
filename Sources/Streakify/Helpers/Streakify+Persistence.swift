//
//  Streakify+Persistence.swift
//  Streakify
//
//  Created by Sean on 26/11/24.
//

import Foundation

extension Streak {
    // do we want to create a new plist for each streak? that sounds a bit inefficient
    static func defaultArchiveURL(for key: String) -> URL {
        let plistName = "\(key).plist"
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documentsDirectory.appendingPathComponent(plistName)
    }

    func save(value: Streak) {
        let archiveURL = archiveURLForKey(value.key)
        let encoder = JSONEncoder()
        let encodedValue = try? encoder.encode(value)
        try? encodedValue?.write(to: archiveURL, options: .noFileProtection)
    }

    static func getValue(
        key: String,
        archiveURLForKey: ArchiveURLForKey = Streak.defaultArchiveURL(for:)
    ) -> Streak? {
        let archiveURL = archiveURLForKey(key)
        let decoder = JSONDecoder()

        if let retrievedValueData = try? Data(contentsOf: archiveURL),
           let decodedValue = try? decoder.decode(Streak.self, from: retrievedValueData) {
            return decodedValue
        }

        return nil
    }
}
