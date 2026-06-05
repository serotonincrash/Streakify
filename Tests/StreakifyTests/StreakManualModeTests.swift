import Foundation
import Testing
@testable import Streakify

@Suite("Streak Manual Mode Tests")
struct StreakManualModeTests {
    @Test("Streak increment requires shouldStreak to be true")
    func manual_incrementStreakRequiresShouldStreak() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let archiveURLForKey = TestSupport.makeArchiveURLForKey(baseDirectory: dir)

            let streak = TestSupport.makeStreak(key: key, mode: .manual, now: now, calendar: calendar, baseDirectory: dir)
            streak.streakValue = 2
            streak.shouldStreak = false

            let didIncrement = try streak.incrementStreak()
            #expect(didIncrement == false)
            #expect(streak.streakValue == 2)

            streak.shouldStreak = true
            let didIncrement2 = try streak.incrementStreak()
            #expect(didIncrement2 == true)
            #expect(streak.streakValue == 3)
            #expect(streak.lastUpdated == now)
            #expect(streak.shouldStreak == false)

            let persisted = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey)
            #expect(persisted?.streakValue == 3)
            #expect(persisted?.lastUpdated == now)
        }
    }

    @Test("Manually breaking streak resets value to 1")
    func manual_breakStreakResetsToOne() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let archiveURLForKey = TestSupport.makeArchiveURLForKey(baseDirectory: dir)

            let streak = TestSupport.makeStreak(key: key, mode: .manual, now: now, calendar: calendar, baseDirectory: dir)
            streak.streakValue = 11
            streak.shouldStreak = true

            try streak.breakStreak()
            #expect(streak.streakValue == 1)
            #expect(streak.lastUpdated == now)
            #expect(streak.streakBroken == now)
            #expect(streak.shouldStreak == false)

            let persisted = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey)
            #expect(persisted?.streakValue == 1)
            #expect(persisted?.streakBroken == now)
        }
    }
}
