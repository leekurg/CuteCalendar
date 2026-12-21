//
//  SelectionStrategy.swift
//  CuteCalendar
//
//  Created by Илья Аникин on 18.02.2026.
//

import Foundation

public protocol SelectionStrategy {
    func select(_ date: Date, in selection: DateIntervalSelection) -> DateIntervalSelection
    func selectRange(start: Date, end: Date, in selection: DateIntervalSelection) -> DateIntervalSelection
    func style(for date: Date, in selection: DateIntervalSelection) -> SelectionStyle

    /// Builds the initial selection from dates passed to the calendar.
    ///
    /// - Parameters:
    ///   - start: Initial selection start, normalized to the start of day.
    ///   - end: Initial selection end, normalized to the start of day.
    ///   - selectableDays: Days which are both selectable and presented.
    func initialSelection(start: Date?, end: Date?, selectableDays: DateInterval) -> DateIntervalSelection

    var isBarRequired: Bool { get }
}

public extension SelectionStrategy {
    var isBarRequired: Bool { false }

    /// Selects given dates in order, dates outside of `selectableDays` are dropped.
    func initialSelection(start: Date?, end: Date?, selectableDays: DateInterval) -> DateIntervalSelection {
        var selection = DateIntervalSelection()

        if let start, selectableDays.contains(start) {
            selection = select(start, in: selection)
        }

        if let end, selectableDays.contains(end) {
            selection = select(end, in: selection)
        }

        return selection
    }
}
