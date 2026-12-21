//
//  MonthStartsTests.swift
//  CuteCalendar
//
//  Created by Илья Аникин on 21.12.2026.
//

import Foundation
import Testing
@testable import CuteCalendar

struct MonthStartsTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: year, month: month, day: day)))
    }

    /// Numbers of months which `monthStarts` returns for the interval.
    private func monthNumbers(from start: Date, to end: Date) -> [Int] {
        DateInterval(start: start, end: end)
            .monthStarts(calendar: calendar)
            .map { calendar.component(.month, from: $0) }
    }

    @Test func fullYearFromFirstDay() throws {
        let months = monthNumbers(from: try date(2026, 6, 1), to: try date(2027, 5, 31))

        #expect(months == [6, 7, 8, 9, 10, 11, 12, 1, 2, 3, 4, 5])
    }

    @Test func intervalStartingMidMonthIncludesEndMonth() throws {
        let months = monthNumbers(from: try date(2026, 6, 15), to: try date(2026, 7, 10))

        #expect(months == [6, 7])
    }

    @Test func intervalWithinSingleMonth() throws {
        let months = monthNumbers(from: try date(2026, 6, 10), to: try date(2026, 6, 20))

        #expect(months == [6])
    }

    @Test func intervalFromLastDayOfMonth() throws {
        let months = monthNumbers(from: try date(2026, 1, 31), to: try date(2026, 2, 28))

        #expect(months == [1, 2])
    }

    @Test func intervalAcrossYearBoundary() throws {
        let months = monthNumbers(from: try date(2026, 11, 15), to: try date(2027, 2, 10))

        #expect(months == [11, 12, 1, 2])
    }

    @Test func monthStartsAreFirstDays() throws {
        let starts = DateInterval(start: try date(2026, 1, 31), end: try date(2026, 5, 15))
            .monthStarts(calendar: calendar)

        #expect(starts.allSatisfy { calendar.component(.day, from: $0) == 1 })
    }
}
