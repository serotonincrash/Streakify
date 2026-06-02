import Foundation
import Testing
@testable import Streakify
@Suite("Date Check Tests")
struct DateChecksTests {
    @Test("isToday matches now reference")
    func isToday_matchesReferenceNow() {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)

        let sameDay = TestSupport.date(2026, 6, 2, 0, 0, 0, calendar: calendar)
        let previousDay = TestSupport.date(2026, 6, 1, 23, 59, 59, calendar: calendar)

        #expect(sameDay.isToday(now: now, calendar: calendar))
        #expect(!previousDay.isToday(now: now, calendar: calendar))
    }

    @Test("isInYesterday uses calendar day")
    func isInYesterday_usesCalendarDayMath() {
        let calendar = TestSupport.calendar()
        let now = TestSupport.date(2026, 6, 2, 12, 0, 0, calendar: calendar)

        let yesterday = TestSupport.date(2026, 6, 1, 1, 0, 0, calendar: calendar)
        let twoDaysAgo = TestSupport.date(2026, 5, 31, 23, 0, 0, calendar: calendar)

        #expect(yesterday.isInYesterday(now: now, calendar: calendar))
        #expect(!twoDaysAgo.isInYesterday(now: now, calendar: calendar))
    }

    @Test("isinYesterday handles daylight savings time")
    func isInYesterday_handlesDST() {
        let calendar = TestSupport.calendar(timeZoneID: "America/Los_Angeles")
        let now = TestSupport.date(2026, 3, 9, 12, 0, 0, calendar: calendar)
        let yesterday = TestSupport.date(2026, 3, 8, 12, 0, 0, calendar: calendar)

        #expect(yesterday.isInYesterday(now: now, calendar: calendar))
    }
}
