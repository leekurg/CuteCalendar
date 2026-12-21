//
//  CalendarControllerTests.swift
//  CuteCalendar
//
//  Created by Илья Аникин on 21.12.2026.
//

import Foundation
import Testing
@testable import CuteCalendar

@MainActor
struct CalendarControllerTests {
    private let calendar = Calendar.current

    private func date(month: Int, day: Int, hour: Int = 0, minute: Int = 0) throws -> Date {
        try #require(
            calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))
        )
    }

    @Test func monthsCoverIntervalStartingMidMonth() async throws {
        let controller = CalendarController(selectableDates: nil, selectionStrategy: .range, calendar: calendar)

        await controller.setup(
            presenting: DateInterval(start: try date(month: 6, day: 15), end: try date(month: 7, day: 10)),
            initialStartDate: nil,
            initialEndDate: nil,
            selectionAnimation: nil
        )

        #expect(controller.months.count == 2)
    }

    @Test func initialRangeIsNormalizedAndMovedIntoSelectableDays() async throws {
        let controller = CalendarController(
            selectableDates: DateInterval(start: try date(month: 6, day: 10), end: try date(month: 6, day: 20)),
            selectionStrategy: .range,
            calendar: calendar
        )

        await controller.setup(
            presenting: DateInterval(start: try date(month: 6, day: 1), end: try date(month: 6, day: 30)),
            initialStartDate: try date(month: 6, day: 5, hour: 14, minute: 30),
            initialEndDate: try date(month: 6, day: 20, hour: 9),
            selectionAnimation: nil
        )

        let expectedStart = try date(month: 6, day: 10)
        let expectedEnd = try date(month: 6, day: 20)

        #expect(controller.selection.start == expectedStart)
        #expect(controller.selection.end == expectedEnd)
    }

    @Test func initialDateIsMovedIntoPresentedMonths() async throws {
        // Selectable days are wider than presented June.
        let controller = CalendarController(
            selectableDates: DateInterval(start: try date(month: 5, day: 1), end: try date(month: 8, day: 31)),
            selectionStrategy: .range,
            calendar: calendar
        )

        await controller.setup(
            presenting: DateInterval(start: try date(month: 6, day: 1), end: try date(month: 6, day: 30)),
            initialStartDate: try date(month: 5, day: 20),
            initialEndDate: nil,
            selectionAnimation: nil
        )

        let expectedStart = try date(month: 6, day: 1)

        #expect(controller.selection.start == expectedStart)
    }

    @Test func selectionIsResetWithoutSelectableDates() async throws {
        let controller = CalendarController(selectableDates: nil, selectionStrategy: .range, calendar: calendar)

        await controller.setup(
            presenting: DateInterval(start: try date(month: 6, day: 1), end: try date(month: 6, day: 30)),
            initialStartDate: try date(month: 6, day: 10),
            initialEndDate: try date(month: 6, day: 15),
            selectionAnimation: nil
        )

        #expect(controller.selection.start == nil)
        #expect(controller.selection.end == nil)
    }
}
