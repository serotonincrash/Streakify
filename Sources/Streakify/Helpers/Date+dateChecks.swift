//
//  Date+dateChecks.swift
//  Streakify
//
//  Created by Sean on 26/11/24.
//

import Foundation

extension Date {
    func isToday() -> Bool {
        isToday(now: .now, calendar: .current)
    }

    func isToday(now: Date, calendar: Calendar) -> Bool {
        calendar.isDate(self, inSameDayAs: now)
    }

    func isInYesterday() -> Bool {
        isInYesterday(now: .now, calendar: .current)
    }

    func isInYesterday(now: Date, calendar: Calendar) -> Bool {
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: now) else { return false }
        return calendar.isDate(self, inSameDayAs: yesterday)
    }
}
