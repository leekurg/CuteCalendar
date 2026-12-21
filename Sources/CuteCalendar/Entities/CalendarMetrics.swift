//
//  CalendarMetrics.swift
//  CuteCalendar
//
//  Created by Илья Аникин on 21.12.2026.
//

import SwiftUI

/// Layout metrics of the calendar computed from the size of its container.
///
/// Values are computed in the order which excludes layout cycles:
/// 1. Months per row and cell width — from the container width and ``CuteCalendarConfig/Layout``.
/// 2. Title and weekday fonts — from the cell width only,
///    so the measured header height never depends on the cell height.
/// 3. Cell height — fits a whole month below the header,
///    bounded by the cell width and ``CuteCalendarConfig/Layout/maxCellHeight``.
/// 4. Day font size and decorations scale — from the final cell size.
struct CalendarMetrics: Equatable, Sendable {
    /// Count of months in a row.
    let monthColumns: Int
    /// Actual width of a month in a row.
    let monthWidth: CGFloat
    /// Horizontal spacing between months in a row.
    let monthSpacing: CGFloat
    /// Size of a day cell.
    let cellSize: CGSize
    /// Font size of a day number.
    let dayFontSize: CGFloat
    /// Font size of a month title.
    let titleFontSize: CGFloat
    /// Font size of a weekday symbol.
    let weekdayFontSize: CGFloat
    /// Scale of day decorations (marks, today indicator) relative to the reference layout.
    ///
    /// Follows the day font size and shrinks in cells smaller than the reference ones.
    let decorScale: CGFloat

    /// - Parameters:
    ///   - containerSize: Size of the calendar's scroll view, **zero** when it is not measured yet.
    ///   - headerHeight: Height of the pinned calendar header.
    ///   - layout: Layout configuration.
    ///   - textScale: Dynamic Type scale relative to the default text size.
    init(
        containerSize: CGSize,
        headerHeight: CGFloat,
        layout: CuteCalendarConfig.Layout,
        textScale: CGFloat
    ) {
        let containerWidth = containerSize.width > 2 * Self.horizontalInset
            ? containerSize.width
            : Self.fallbackContainerWidth
        let availableWidth = containerWidth - 2 * Self.horizontalInset
        let monthColumns = Self.monthColumns(availableWidth: availableWidth, layout: layout)
        let monthWidth = (availableWidth - CGFloat(monthColumns - 1) * layout.monthSpacing) / CGFloat(monthColumns)
        let cellWidth = monthWidth / CGFloat(Calendar.daysInWeek)

        // The header height is measured and used for the cell height below,
        // so header fonts must not depend on the cell height.
        let widthSide = min(cellWidth, layout.maxCellHeight)
        let titleFontSize = Self.fontSize(reference: Self.referenceTitleFontSize, cellSide: widthSide) * textScale
        let weekdayFontSize = Self.fontSize(reference: Self.referenceWeekdayFontSize, cellSide: widthSide) * textScale

        let fitHeight: CGFloat
        if containerSize.height > 0 {
            let gridHeight = containerSize.height
                - headerHeight
                - Self.lineHeight(fontSize: titleFontSize)
                - Self.titleSpacing
            fitHeight = gridHeight / CGFloat(Self.maxWeeksInMonth) - Self.rowGap
        } else {
            fitHeight = .infinity
        }

        let cellHeight = max(1, min(cellWidth, layout.maxCellHeight, max(Self.minCellHeight, fitHeight)))
        let cellSide = min(cellWidth, cellHeight)
        let dayFontSize = min(
            Self.baseDayFontSize(cellSide: cellSide) * textScale,
            cellSide * Self.maxDayFontToCellRatio
        )

        self.monthColumns = monthColumns
        self.monthWidth = monthWidth
        self.monthSpacing = layout.monthSpacing
        self.cellSize = CGSize(width: cellWidth, height: cellHeight)
        self.dayFontSize = dayFontSize
        self.titleFontSize = titleFontSize
        self.weekdayFontSize = weekdayFontSize
        self.decorScale = min(
            dayFontSize / Self.referenceDayFontSize,
            cellSide / Self.referenceMinCellSide
        )
    }

    /// Height of a month view with given count of weeks.
    func monthHeight(weeks: Int) -> CGFloat {
        Self.lineHeight(fontSize: titleFontSize)
            + Self.titleSpacing
            + CGFloat(weeks) * (cellSize.height + Self.rowGap)
    }
}

// MARK: - Constants
extension CalendarMetrics {
    /// Horizontal inset of the calendar content from the container edges.
    static let horizontalInset: CGFloat = 16
    /// Vertical spacing between a month title and its days grid.
    static let titleSpacing: CGFloat = 10
    /// Vertical gap between weeks of a month.
    static let rowGap: CGFloat = 1
    /// Vertical spacing between rows of months.
    static let monthRowSpacing: CGFloat = 30
    /// Lower bound of the cell height computed to fit a whole month on the screen.
    static let minCellHeight: CGFloat = 35
    /// Max count of weeks in a month grid.
    static let maxWeeksInMonth = 6

    /// Day font size of the reference layout: iPhone in portrait with default Dynamic Type.
    static let referenceDayFontSize: CGFloat = 17
    /// Month title font size of the reference layout.
    static let referenceTitleFontSize: CGFloat = 20
    /// Weekday font size of the reference layout.
    static let referenceWeekdayFontSize: CGFloat = 17
    /// The largest cell side which keeps reference font sizes, fonts grow proportionally beyond it.
    ///
    /// Covers all iPhones in portrait, so their look stays unchanged.
    static let referenceCellSide: CGFloat = 60
    /// The smallest cell side which keeps the reference day font size and decorations,
    /// they shrink proportionally in smaller cells.
    static let referenceMinCellSide: CGFloat = 50
    /// Lower bound of the day font size in compact cells with default Dynamic Type.
    static let minDayFontSize: CGFloat = 15
    /// Max ratio of the day font size to the cell side, keeps two digits inside of the selection circle.
    static let maxDayFontToCellRatio: CGFloat = 0.55
    /// Approximate ratio of the system font line height to its size.
    static let lineHeightRatio: CGFloat = 1.2
    /// Container width used until the container is measured.
    static let fallbackContainerWidth: CGFloat = 402
}

// MARK: - Calculations
extension CalendarMetrics {
    /// Approximate line height of the system font of given size.
    static func lineHeight(fontSize: CGFloat) -> CGFloat {
        fontSize * lineHeightRatio
    }

    /// Returns a vertical anchor for `ScrollViewProxy.scrollTo(_:anchor:)`
    /// which places the top of a target view right below the pinned header.
    ///
    /// `scrollTo` aligns the same unit point of the target and of the visible area,
    /// so the target's top lands at `anchorY * (containerHeight - targetHeight)`.
    static func scrollAnchorY(headerHeight: CGFloat, containerHeight: CGFloat, targetHeight: CGFloat) -> CGFloat {
        let freeHeight = containerHeight - targetHeight
        guard freeHeight > 0 else { return 0 }

        return headerHeight / freeHeight
    }

    private static func monthColumns(availableWidth: CGFloat, layout: CuteCalendarConfig.Layout) -> Int {
        let monthUnit = layout.monthWidth + layout.monthSpacing
        guard monthUnit > 0 else { return 1 }

        let columns = ((availableWidth + layout.monthSpacing) / monthUnit).rounded(.down)
        guard columns.isFinite, columns > 1 else { return 1 }

        return Int(columns)
    }

    /// Returns `reference` size up to the reference cell side and grows it proportionally beyond.
    private static func fontSize(reference: CGFloat, cellSide: CGFloat) -> CGFloat {
        max(reference, cellSide * reference / referenceCellSide)
    }

    /// Returns the day font size for default Dynamic Type: the reference size in regular cells,
    /// shrinks down to ``minDayFontSize`` in compact cells and grows in large ones.
    private static func baseDayFontSize(cellSide: CGFloat) -> CGFloat {
        let compactSize = cellSide * referenceDayFontSize / referenceMinCellSide
        let grownSize = cellSide * referenceDayFontSize / referenceCellSide

        return max(minDayFontSize, min(referenceDayFontSize, compactSize), grownSize)
    }
}

// MARK: - Grid columns
extension CalendarMetrics {
    /// Columns of the months grid.
    var monthGridColumns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: monthSpacing, alignment: .top),
            count: monthColumns
        )
    }

    /// Columns of a month's days grid.
    var dayColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 0), count: Calendar.daysInWeek)
    }
}
