import Foundation
import Testing
@testable import Streakify

@Suite("Persistence Tests")
struct PersistenceTests {
    @Test("Saving and loading persists all Codable fields")
    func saveLoadRoundTripPersistsAllCodableFields() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)
        let lastUpdated = TestSupport.date(2026, 6, 1, 9, 0, 0, calendar: calendar)
        let brokenAt = TestSupport.date(2026, 5, 31, 8, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let archiveURLForKey = TestSupport.makeArchiveURLForKey(baseDirectory: dir)

            let streak = TestSupport.makeStreak(key: key, mode: .manual, now: now, calendar: calendar, baseDirectory: dir)
            streak.streakValue = 42
            streak.lastUpdated = lastUpdated
            streak.shouldStreak = true
            streak.streakBroken = brokenAt
            streak.save(value: streak)

            let loaded = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey)
            #expect(loaded?.streakValue == 42)
            #expect(loaded?.lastUpdated == lastUpdated)
            #expect(loaded?.shouldStreak == true)
            #expect(loaded?.streakBroken == brokenAt)
            #expect(loaded?.streakMode == .manual)
        }
    }

    @Test("Initialiser loads values from storage")
    func initLoadsExistingValueFromInjectedStorage() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)
        let lastUpdated = TestSupport.date(2026, 6, 1, 9, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString

            let seeded = TestSupport.makeStreak(key: key, mode: .manual, now: now, calendar: calendar, baseDirectory: dir)
            seeded.streakValue = 9
            seeded.lastUpdated = lastUpdated
            seeded.shouldStreak = true
            seeded.save(value: seeded)

            let loadedViaInit = TestSupport.makeStreak(key: key, mode: .manual, now: now, calendar: calendar, baseDirectory: dir)
            #expect(loadedViaInit.streakValue == 9)
            #expect(loadedViaInit.lastUpdated == lastUpdated)
            #expect(loadedViaInit.shouldStreak == true)
        }
    }
}
