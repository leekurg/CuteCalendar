//
//  InitialSelectionTests.swift
//  CuteCalendar
//
//  Created by Илья Аникин on 21.12.2026.
//

import Foundation
import Testing
@testable import CuteCalendar

/// Selectable days in all tests: 10.06.2026 – 20.06.2026.
struct InitialSelectionTests {
    private let calendar = Calendar.current

    private func day(_ dayOfMonth: Int) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: 2026, month: 6, day: dayOfMonth)))
    }

    private func selectableDays() throws -> DateInterval {
        DateInterval(start: try day(10), end: try day(20))
    }

    /// Days of month of the selection start and end.
    private func days(of selection: DateIntervalSelection) -> [Int?] {
        [selection.start, selection.end].map { date in
            date.map { calendar.component(.day, from: $0) }
        }
    }

    private func rangeSelection(start: Int?, end: Int?) throws -> DateIntervalSelection {
        RangeSelectionStrategy().initialSelection(
            start: try start.map { try day($0) },
            end: try end.map { try day($0) },
            selectableDays: try selectableDays()
        )
    }

    // MARK: - Range

    @Test func emptySelectionStaysEmpty() throws {
        let selection = try rangeSelection(start: nil, end: nil)

        #expect(days(of: selection) == [nil, nil])
    }

    @Test func rangeInsideSelectableDaysIsKept() throws {
        let selection = try rangeSelection(start: 12, end: 15)

        #expect(days(of: selection) == [12, 15])
    }

    @Test func startBeforeSelectableDaysMovesToFirstDay() throws {
        let selection = try rangeSelection(start: 5, end: 15)

        #expect(days(of: selection) == [10, 15])
    }

    @Test func endAfterSelectableDaysMovesToLastDay() throws {
        let selection = try rangeSelection(start: 12, end: 25)

        #expect(days(of: selection) == [12, 20])
    }

    @Test func rangeCoveringSelectableDaysIsCut() throws {
        let selection = try rangeSelection(start: 5, end: 25)

        #expect(days(of: selection) == [10, 20])
    }

    @Test func rangeTouchingSelectableDaysBecomesSingleDay() throws {
        let selection = try rangeSelection(start: 5, end: 10)

        #expect(days(of: selection) == [10, 10])
    }

    @Test(arguments: zip([1, 21, 25], [5, 25, 21]))
    func rangeOutsideSelectableDaysIsReset(start: Int, end: Int) throws {
        let selection = try rangeSelection(start: start, end: end)

        #expect(days(of: selection) == [nil, nil])
    }

    @Test func reversedRangeIsOrdered() throws {
        let selection = try rangeSelection(start: 25, end: 12)

        #expect(days(of: selection) == [12, 20])
    }

    @Test func singleStartOutsideMovesToNearestDay() throws {
        let selection = try rangeSelection(start: 5, end: nil)

        #expect(days(of: selection) == [10, nil])
    }

    @Test func singleEndOutsideMovesToNearestDay() throws {
        let selection = try rangeSelection(start: nil, end: 25)

        #expect(days(of: selection) == [20, nil])
    }

    @Test func singleDateInsideIsKept() throws {
        let selection = try rangeSelection(start: 15, end: nil)

        #expect(days(of: selection) == [15, nil])
    }

    // MARK: - Default behavior

    @Test func singleStrategyDropsDateOutsideSelectableDays() throws {
        let selection = SingleSelectionStrategy().initialSelection(
            start: try day(5),
            end: nil,
            selectableDays: try selectableDays()
        )

        #expect(days(of: selection) == [nil, nil])
    }

    @Test func singleStrategyKeepsDateInsideSelectableDays() throws {
        let selection = SingleSelectionStrategy().initialSelection(
            start: try day(15),
            end: nil,
            selectableDays: try selectableDays()
        )

        #expect(days(of: selection) == [15, nil])
    }
}
