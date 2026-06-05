//
//  Streak.swift
//  Streakify
//
//  Created by Sean on 26/11/24.
//

import Foundation

@Observable
public class Streak: Codable {
    internal typealias Now = () -> Date
    internal typealias ArchiveURLForKey = (String) -> URL

    /// The streak value.
    /// This is automatically updated on access if the streak mode is `daily`, or on calls of `incrementStreak()` if the streak mode is `manual` or `dailyTracked`
    var streakValue: Int = 0
    var lastUpdated: Date = .distantPast
    var key: String
    var shouldStreak: Bool = false
    var streakBroken: Date = .distantPast
    var streakMode: StreakMode

    private let now: Now
    private let calendar: Calendar
    internal let archiveURLForKey: ArchiveURLForKey

    public init(key: String, streakMode: StreakMode = .daily) {
        self.now = { .now }
        self.calendar = .current
        self.archiveURLForKey = Streak.defaultArchiveURL(for:)

        self.key = key
        self.streakMode = streakMode

        loadPersistedStateIfPresent()
        updateShouldStreakForCurrentMode()
    }

    internal init(
        key: String,
        streakMode: StreakMode = .daily,
        now: @escaping Now,
        calendar: Calendar,
        archiveURLForKey: @escaping ArchiveURLForKey
    ) {
        self.now = now
        self.calendar = calendar
        self.archiveURLForKey = archiveURLForKey

        self.key = key
        self.streakMode = streakMode

        loadPersistedStateIfPresent()
        updateShouldStreakForCurrentMode()
    }

    private func loadPersistedStateIfPresent() {
        if let streak = Streak.getValue(key: key, archiveURLForKey: archiveURLForKey) {
            self.streakValue = streak.streakValue
            self.lastUpdated = streak.lastUpdated
            self.key = streak.key
            self.shouldStreak = streak.shouldStreak
            self.streakBroken = streak.streakBroken
            self.streakMode = streak.streakMode
        }
    }

    private func updateShouldStreakForCurrentMode() {
        switch streakMode {
        case .daily, .dailyTracked:
            self.shouldStreak = !lastUpdated.isToday(now: now(), calendar: calendar)
        case .manual:
            break
        }
    }

    public var value: Int {
        switch self.streakMode {
        case .daily:
            if self.shouldStreak {
                if lastUpdated.isInYesterday(now: now(), calendar: calendar) {
                    // streak was updated yesterday and hasn't today
                    self.lastUpdated = now()
                    self.shouldStreak = false
                    self.streakValue += 1
                    save(value: self)
                    return self.streakValue
                } else {
                    // streak should be updated but wasn't streaked yesterday
                    self.lastUpdated = now()
                    self.streakBroken = now()
                    self.shouldStreak = false
                    self.streakValue = 1
                    save(value: self)
                    return self.streakValue
                }
            } else {
                return self.streakValue
            }
        case .dailyTracked:
            // dont change streak value until incrementStreak called
            return self.streakValue
        case .manual:
            return self.streakValue
        }
    }

    /// Breaks the streak in a manual streak mode.
    /// If `incrementStreak()` is called and `shouldStreak()` is false, this resets the streak value to 1.
    public func breakStreak() throws {
        guard (self.streakMode == .manual || self.streakMode == .dailyTracked) else {
            throw StreakError.unsupportedMode
        }

        self.lastUpdated = now()
        self.streakBroken = now()
        self.shouldStreak = false
        self.streakValue = 1
        save(value: self)
    }

    /// Increments the streak in a manual streak mode.
    /// Also disables streaking until `shouldStreak` is manually set to `true` again.
    @discardableResult
    public func incrementStreak() throws -> Bool {
        guard (streakMode == .manual || streakMode == .dailyTracked) else { throw StreakError.unsupportedMode }

        if self.streakMode == .dailyTracked {
            if self.shouldStreak {
                if lastUpdated.isInYesterday(now: now(), calendar: calendar) {
                    // streak was updated yesterday and hasn't today
                    self.lastUpdated = now()
                    self.shouldStreak = false
                    self.streakValue += 1
                    save(value: self)
                    return true
                } else {
                    // streak should be updated but wasn't streaked yesterday
                    self.lastUpdated = now()
                    self.streakBroken = now()
                    self.shouldStreak = false
                    self.streakValue = 1
                    save(value: self)
                    return false
                }
            } else {
                // dont touch the streak
                return false
            }
        } else if self.shouldStreak {
            self.lastUpdated = now()
            self.streakValue += 1
            self.shouldStreak = false
            save(value: self)
            return true
        } else {
            return false
        }
    }

    private enum CodingKeys: String, CodingKey {
        case streakValue
        case lastUpdated
        case key
        case shouldStreak
        case streakBroken
        case streakMode
    }

    public required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.streakValue = try container.decode(Int.self, forKey: .streakValue)
        self.lastUpdated = try container.decode(Date.self, forKey: .lastUpdated)
        self.key = try container.decode(String.self, forKey: .key)
        self.shouldStreak = try container.decode(Bool.self, forKey: .shouldStreak)
        self.streakBroken = try container.decode(Date.self, forKey: .streakBroken)
        self.streakMode = try container.decode(StreakMode.self, forKey: .streakMode)

        self.now = { .now }
        self.calendar = .current
        self.archiveURLForKey = Streak.defaultArchiveURL(for:)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(streakValue, forKey: .streakValue)
        try container.encode(lastUpdated, forKey: .lastUpdated)
        try container.encode(key, forKey: .key)
        try container.encode(shouldStreak, forKey: .shouldStreak)
        try container.encode(streakBroken, forKey: .streakBroken)
        try container.encode(streakMode, forKey: .streakMode)
    }
}
