//
//  CalendarSettings.swift
//  CuteCalendarExample
//
//  Created by Илья Аникин on 21.12.2026.
//

import CuteCalendar
import SwiftUI

/// Calendar parameters edited on the settings tab.
struct CalendarSettings {
    var presentableStart: Date
    var presentableEnd: Date
    var selectableStart: Date
    var selectableEnd: Date

    var tintColor: Color = .indigo
    var selectionPrimaryColor: Color = .orange
    var selectionSecondaryColor: Color = .brown.opacity(0.2)
    var selectionTextColor: Color = .white
    var isSelectionAnimated = true

    var markColor: Color = .red
    var markDiameter: Double = 7
    var markTopPadding: Double = 3

    var monthWidth: CGFloat = 330
    var monthSpacing: CGFloat = 24
    var maxCellHeight: CGFloat = 64

    var startLabel = "-"
    var endLabel = "-"

    /// Presentable dates: 12 months around today, 6 before the current month, the current one and 5 after.
    /// Selectable dates: the same months without the first and the last one.
    init() {
        let calendar = Calendar.current
        let currentMonth = Date.now.firstDayOfMonth(calendar: calendar) ?? .now
        let start = calendar.date(byAdding: .month, value: -6, to: currentMonth) ?? currentMonth

        presentableStart = start
        presentableEnd = calendar.date(byAdding: DateComponents(month: 12, second: -1), to: start) ?? start
        selectableStart = calendar.date(byAdding: .month, value: 1, to: start) ?? start
        selectableEnd = calendar.date(byAdding: DateComponents(month: 11, second: -1), to: start) ?? start
    }

    /// Bounds are ordered: `DateInterval` does not allow an end before its start.
    var presentableDates: DateInterval {
        DateInterval(start: min(presentableStart, presentableEnd), end: max(presentableStart, presentableEnd))
    }

    /// Bounds are ordered: `DateInterval` does not allow an end before its start.
    var selectableDates: DateInterval {
        DateInterval(start: min(selectableStart, selectableEnd), end: max(selectableStart, selectableEnd))
    }

    /// Writes the settings into the calendar config.
    func apply(to config: inout CuteCalendarConfig) {
        config.tintColor = tintColor
        config.selection.colors = .init(
            primary: selectionPrimaryColor,
            secondary: selectionSecondaryColor,
            text: selectionTextColor
        )
        config.selection.animation = isSelectionAnimated ? .easeInOut(duration: 0.2) : nil
        config.mark = .init(color: markColor, diameter: markDiameter, topPadding: markTopPadding)
        config.layout = .init(monthWidth: monthWidth, monthSpacing: monthSpacing, maxCellHeight: maxCellHeight)
        config.labels = .init(start: LocalizedStringKey(startLabel), end: LocalizedStringKey(endLabel))
    }
}
