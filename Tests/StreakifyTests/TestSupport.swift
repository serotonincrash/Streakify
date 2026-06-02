import Foundation
import Testing
@testable import Streakify

enum TestSupport {
    static func calendar(timeZoneID: String = "UTC") -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZoneID) ?? .gmt
        return calendar
    }

    static func date(
        _ year: Int,
        _ month: Int,
        _ day: Int,
        _ hour: Int = 0,
        _ minute: Int = 0,
        _ second: Int = 0,
        calendar: Calendar
    ) -> Date {
        let components = DateComponents(
            timeZone: calendar.timeZone,
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            second: second
        )
        return calendar.date(from: components)!
    }

    static func withTemporaryDirectory<T>(_ body: (URL) throws -> T) throws -> T {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        return try body(directory)
    }

    static func makeArchiveURLForKey(baseDirectory: URL) -> Streak.ArchiveURLForKey {
        { key in baseDirectory.appendingPathComponent("\(key).plist") }
    }

    static func makeStreak(
        key: String,
        mode: Streak.StreakMode,
        now: Date,
        calendar: Calendar,
        baseDirectory: URL
    ) -> Streak {
        Streak(
            key: key,
            streakMode: mode,
            now: { now },
            calendar: calendar,
            archiveURLForKey: makeArchiveURLForKey(baseDirectory: baseDirectory)
        )
    }
}
