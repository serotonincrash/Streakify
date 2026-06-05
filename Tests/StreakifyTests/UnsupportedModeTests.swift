import Foundation
import Testing
@testable import Streakify

@Suite("Mode Constraint Tests")
struct UnsupportedModeTests {
    @Test("Calling increment with daily streak throws unsupported mode error")
    func daily_incrementAndBreakThrowUnsupportedMode() throws {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)

        try TestSupport.withTemporaryDirectory { dir in
            let key = UUID().uuidString
            let streak = TestSupport.makeStreak(key: key, mode: .daily, now: now, calendar: calendar, baseDirectory: dir)

            do {
                _ = try streak.incrementStreak()
                #expect(Bool(false), "Expected incrementStreak() to throw")
            } catch StreakError.unsupportedMode {
                #expect(true)
            } catch {
                #expect(Bool(false), "Unexpected error: \(error)")
            }

            do {
                try streak.breakStreak()
                #expect(Bool(false), "Expected breakStreak() to throw")
            } catch StreakError.unsupportedMode {
                #expect(true)
            } catch {
                #expect(Bool(false), "Unexpected error: \(error)")
            }
        }
    }
}
