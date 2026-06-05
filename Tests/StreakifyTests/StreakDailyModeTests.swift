import Foundation
import Testing
@testable import Streakify

@Suite("Streak Daily Mode Tests")
struct StreakDailyModeTests {
    
    @Test("Streak value access is no-op when updated in the day")
    func daily_valueIsNoopWhenAlreadyUpdatedToday() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let archiveURLForKey = TestSupport.makeArchiveURLForKey(baseDirectory: dir)

            let seeded = TestSupport.makeStreak(key: key, mode: .daily, now: now, calendar: calendar, baseDirectory: dir)
            seeded.streakValue = 5
            seeded.lastUpdated = now
            seeded.streakBroken = .distantPast
            seeded.save(value: seeded)

            let streak = TestSupport.makeStreak(key: key, mode: .daily, now: now, calendar: calendar, baseDirectory: dir)
            #expect(streak.shouldStreak == false)
            #expect(streak.value == 5)
            #expect(streak.lastUpdated == now)

            let persisted = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey)
            #expect(persisted?.streakValue == 5)
        }
    }

    @Test("Daily streak increments on access when last updated date was yesterday")
    func daily_valueIncrementsWhenLastUpdatedWasYesterday() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)
        let yesterday = TestSupport.date(2026, 6, 1, 12, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let archiveURLForKey = TestSupport.makeArchiveURLForKey(baseDirectory: dir)

            let seeded = TestSupport.makeStreak(key: key, mode: .daily, now: now, calendar: calendar, baseDirectory: dir)
            seeded.streakValue = 3
            seeded.lastUpdated = yesterday
            seeded.streakBroken = .distantPast
            seeded.save(value: seeded)

            let streak = TestSupport.makeStreak(key: key, mode: .daily, now: now, calendar: calendar, baseDirectory: dir)
            #expect(streak.shouldStreak == true)

            #expect(streak.value == 4)
            #expect(streak.shouldStreak == false)
            #expect(streak.lastUpdated == now)

            let persisted = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey)
            #expect(persisted?.streakValue == 4)
            #expect(persisted?.lastUpdated == now)
        }
    }

    @Test("Daily streak breaks on access when last updated date was not yesterday")
    func daily_valueResetsWhenLastUpdatedWasNotYesterday() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)
        let twoDaysAgo = TestSupport.date(2026, 5, 31, 12, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let archiveURLForKey = TestSupport.makeArchiveURLForKey(baseDirectory: dir)

            let seeded = TestSupport.makeStreak(key: key, mode: .daily, now: now, calendar: calendar, baseDirectory: dir)
            seeded.streakValue = 10
            seeded.lastUpdated = twoDaysAgo
            seeded.streakBroken = .distantPast
            seeded.save(value: seeded)

            let streak = TestSupport.makeStreak(key: key, mode: .daily, now: now, calendar: calendar, baseDirectory: dir)
            #expect(streak.shouldStreak == true)

            #expect(streak.value == 1)
            #expect(streak.shouldStreak == false)
            #expect(streak.lastUpdated == now)
            #expect(streak.streakBroken == now)

            let persisted = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey)
            #expect(persisted?.streakValue == 1)
            #expect(persisted?.streakBroken == now)
        }
    }
}
