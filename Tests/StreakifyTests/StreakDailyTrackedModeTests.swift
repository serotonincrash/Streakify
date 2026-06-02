import Foundation
import Testing
@testable import Streakify

@Suite("Streak Daily Tracked Mode Tests")
struct StreakDailyTrackedModeTests {
    @Test("Streak value does not auto increment on value access")
    func dailyTracked_valueDoesNotAutoIncrement() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)
        let yesterday = TestSupport.date(2026, 6, 1, 12, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let archiveURLForKey = TestSupport.makeArchiveURLForKey(baseDirectory: dir)

            let seeded = TestSupport.makeStreak(key: key, mode: .dailyTracked, now: now, calendar: calendar, baseDirectory: dir)
            seeded.streakValue = 3
            seeded.lastUpdated = yesterday
            seeded.save(value: seeded)

            let streak = TestSupport.makeStreak(key: key, mode: .dailyTracked, now: now, calendar: calendar, baseDirectory: dir)
            #expect(streak.shouldStreak == true)
            #expect(streak.value == 3)

            let persisted = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey)
            #expect(persisted?.streakValue == 3)
        }
    }

    @Test("Streak value increments when last updated is yesterday and incrementStreak is called")
    func dailyTracked_incrementStreakIncrementsWhenYesterday() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)
        let yesterday = TestSupport.date(2026, 6, 1, 12, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let archiveURLForKey = TestSupport.makeArchiveURLForKey(baseDirectory: dir)

            let seeded = TestSupport.makeStreak(key: key, mode: .dailyTracked, now: now, calendar: calendar, baseDirectory: dir)
            seeded.streakValue = 7
            seeded.lastUpdated = yesterday
            seeded.save(value: seeded)

            let streak = TestSupport.makeStreak(key: key, mode: .dailyTracked, now: now, calendar: calendar, baseDirectory: dir)
            #expect(streak.shouldStreak == true)

            let didIncrement = try streak.incrementStreak()
            #expect(didIncrement == true)
            #expect(streak.streakValue == 8)
            #expect(streak.lastUpdated == now)
            #expect(streak.shouldStreak == false)

            let persisted = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey)
            #expect(persisted?.streakValue == 8)
            #expect(persisted?.lastUpdated == now)
        }
    }

    @Test("Streak value does not increment when last updated is today and incrementStreak is called") func dailyTracked_incrementStreakIsNoopWhenAlreadyUpdatedToday() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let archiveURLForKey = TestSupport.makeArchiveURLForKey(baseDirectory: dir)

            let seeded = TestSupport.makeStreak(key: key, mode: .dailyTracked, now: now, calendar: calendar, baseDirectory: dir)
            seeded.streakValue = 2
            seeded.lastUpdated = now
            seeded.save(value: seeded)

            let streak = TestSupport.makeStreak(key: key, mode: .dailyTracked, now: now, calendar: calendar, baseDirectory: dir)
            #expect(streak.shouldStreak == false)

            let didIncrement = try streak.incrementStreak()
            #expect(didIncrement == false)
            #expect(streak.streakValue == 2)

            let persisted = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey)
            #expect(persisted?.streakValue == 2)
        }
    }

    @Test("Streak breaks when last updated is not yesterday and incrementStreak is called") func dailyTracked_incrementStreakResetsWhenMissedDay() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)
        let twoDaysAgo = TestSupport.date(2026, 5, 31, 12, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let archiveURLForKey = TestSupport.makeArchiveURLForKey(baseDirectory: dir)

            let seeded = TestSupport.makeStreak(key: key, mode: .dailyTracked, now: now, calendar: calendar, baseDirectory: dir)
            seeded.streakValue = 9
            seeded.lastUpdated = twoDaysAgo
            seeded.save(value: seeded)

            let streak = TestSupport.makeStreak(key: key, mode: .dailyTracked, now: now, calendar: calendar, baseDirectory: dir)
            #expect(streak.shouldStreak == true)

            let didIncrement = try streak.incrementStreak()
            #expect(didIncrement == false)
            #expect(streak.streakValue == 1)
            #expect(streak.streakBroken == now)

            let persisted = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey)
            #expect(persisted?.streakValue == 1)
            #expect(persisted?.streakBroken == now)
        }
    }
}
