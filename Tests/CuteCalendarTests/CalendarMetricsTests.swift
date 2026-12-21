//
//  CalendarMetricsTests.swift
//  CuteCalendar
//
//  Created by Илья Аникин on 21.12.2026.
//

import SwiftUI
import Testing
@testable import CuteCalendar

struct CalendarMetricsTests {
    private let tolerance: CGFloat = 0.001
    private var defaultLayout: CuteCalendarConfig.Layout { .default }

    private func metrics(
        width: CGFloat,
        height: CGFloat = 874,
        headerHeight: CGFloat = 100,
        layout: CuteCalendarConfig.Layout = .default,
        textScale: CGFloat = 1
    ) -> CalendarMetrics {
        CalendarMetrics(
            containerSize: CGSize(width: width, height: height),
            headerHeight: headerHeight,
            layout: layout,
            textScale: textScale
        )
    }

    // MARK: - Columns

    @Test(arguments: zip(
        [375, 440, 744, 1032, 1133, 1376, 750, 840, 667] as [CGFloat],
        [1, 1, 2, 2, 3, 3, 2, 2, 1]
    ))
    func monthColumnsForReferenceWidths(width: CGFloat, expectedColumns: Int) {
        #expect(metrics(width: width).monthColumns == expectedColumns)
    }

    @Test func customMonthWidthChangesColumns() {
        let layout = CuteCalendarConfig.Layout(monthWidth: 200, monthSpacing: 24, maxCellHeight: 64)

        #expect(metrics(width: 744, layout: layout).monthColumns == 3)
    }

    @Test func nonPositiveMonthWidthFallsBackToSingleColumn() {
        let layout = CuteCalendarConfig.Layout(monthWidth: 0, monthSpacing: 0, maxCellHeight: 64)

        #expect(metrics(width: 744, layout: layout).monthColumns == 1)
    }

    @Test(arguments: [402, 744, 1133, 1376] as [CGFloat])
    func monthsFillTheRow(width: CGFloat) {
        let result = metrics(width: width)
        let columns = CGFloat(result.monthColumns)
        let rowWidth = columns * result.monthWidth + (columns - 1) * result.monthSpacing

        #expect(abs(rowWidth - (width - 2 * CalendarMetrics.horizontalInset)) < tolerance)
        #expect(result.monthWidth >= defaultLayout.monthWidth)
    }

    // MARK: - Cell height

    @Test(arguments: [320, 375, 402, 440, 667, 744, 750, 874, 1032, 1133, 1376, 2000] as [CGFloat])
    func cellHeightStaysInBounds(width: CGFloat) {
        for height in [0, 200, 330, 400, 700, 1000, 1366] as [CGFloat] {
            for headerHeight in [0, 80, 120] as [CGFloat] {
                let cell = metrics(width: width, height: height, headerHeight: headerHeight).cellSize
                let lowerBound = min(CalendarMetrics.minCellHeight, cell.width, defaultLayout.maxCellHeight)

                #expect(cell.height <= cell.width + tolerance)
                #expect(cell.height <= defaultLayout.maxCellHeight + tolerance)
                #expect(cell.height >= lowerBound - tolerance)
            }
        }
    }

    @Test(arguments: [330, 360, 400, 500, 700, 874, 1032] as [CGFloat])
    func wholeMonthFitsBelowHeaderUnlessClamped(height: CGFloat) {
        let headerHeight: CGFloat = 90

        for width in [402, 750, 874, 1180] as [CGFloat] {
            let result = metrics(width: width, height: height, headerHeight: headerHeight)
            guard result.cellSize.height > CalendarMetrics.minCellHeight else { continue }

            let monthHeight = result.monthHeight(weeks: CalendarMetrics.maxWeeksInMonth)
            #expect(monthHeight <= height - headerHeight + tolerance)
        }
    }

    @Test func containerLowerThanHeaderClampsCellHeight() {
        let result = metrics(width: 402, height: 50, headerHeight: 100)

        #expect(result.cellSize.height == CalendarMetrics.minCellHeight)
    }

    // MARK: - Degenerate input

    @Test func unmeasuredContainerUsesReferenceLayout() {
        let result = CalendarMetrics(containerSize: .zero, headerHeight: 0, layout: .default, textScale: 1)

        #expect(result.monthColumns == 1)
        #expect(result.cellSize.width.isFinite && result.cellSize.width > 0)
        #expect(result.cellSize.height == result.cellSize.width)
        #expect(result.dayFontSize == CalendarMetrics.referenceDayFontSize)
    }

    @Test func veryWideContainerProducesFiniteMetrics() {
        let result = metrics(width: 10_000)

        #expect(result.monthColumns > 3)
        #expect(result.monthWidth.isFinite)
        #expect(result.cellSize.height.isFinite)
        #expect(result.dayFontSize.isFinite)
    }

    // MARK: - Fonts

    @Test(arguments: [393, 402, 440] as [CGFloat])
    func iPhonePortraitKeepsReferenceFonts(width: CGFloat) {
        let result = metrics(width: width)

        #expect(result.dayFontSize == CalendarMetrics.referenceDayFontSize)
        #expect(result.titleFontSize == CalendarMetrics.referenceTitleFontSize)
        #expect(result.weekdayFontSize == CalendarMetrics.referenceWeekdayFontSize)
        #expect(result.decorScale == 1)
    }

    /// iPhone SE / mini in portrait: the cell side 49 is a bit less than `referenceMinCellSide`.
    @Test func smallestPortraitCellShrinksDayFontSlightly() {
        let result = metrics(width: 375)

        #expect(result.dayFontSize < CalendarMetrics.referenceDayFontSize)
        #expect(result.dayFontSize > CalendarMetrics.referenceDayFontSize - 0.5)
        #expect(result.decorScale < 1)
        #expect(result.titleFontSize == CalendarMetrics.referenceTitleFontSize)
        #expect(result.weekdayFontSize == CalendarMetrics.referenceWeekdayFontSize)
    }

    /// iPhone in landscape: the cell height is clamped to `minCellHeight`.
    @Test func compactCellUsesMinDayFontAndSmallerDecorations() {
        let result = metrics(width: 750, height: 330, headerHeight: 80)
        let cellSide = min(result.cellSize.width, result.cellSize.height)

        #expect(abs(result.cellSize.height - CalendarMetrics.minCellHeight) < tolerance)
        #expect(result.dayFontSize == CalendarMetrics.minDayFontSize)
        #expect(abs(result.decorScale - cellSide / CalendarMetrics.referenceMinCellSide) < tolerance)
    }

    @Test func dayFontShrinksGraduallyBetweenCompactAndReferenceCells() {
        // Cell height 45: between `minCellHeight` and `referenceMinCellSide`.
        let result = metrics(width: 750, height: 390, headerHeight: 80)

        #expect(abs(result.cellSize.height - 45) < tolerance)
        #expect(result.dayFontSize > CalendarMetrics.minDayFontSize)
        #expect(result.dayFontSize < CalendarMetrics.referenceDayFontSize)
    }

    @Test func largeDynamicTypeIsLimitedByCell() {
        let result = metrics(width: 402, textScale: 3)
        let cellSide = min(result.cellSize.width, result.cellSize.height)

        #expect(result.dayFontSize <= cellSide * CalendarMetrics.maxDayFontToCellRatio + tolerance)
        #expect(result.titleFontSize > CalendarMetrics.referenceTitleFontSize)
    }

    @Test func smallDynamicTypeShrinksFonts() {
        let result = metrics(width: 402, textScale: 0.8)

        #expect(result.dayFontSize < CalendarMetrics.referenceDayFontSize)
        #expect(result.decorScale < 1)
    }

    @Test func fontsGrowInLargeCells() {
        let result = metrics(width: 1032, height: 1376)

        #expect(result.dayFontSize > CalendarMetrics.referenceDayFontSize)
        #expect(result.decorScale > 1)
    }

    // MARK: - Scroll anchor

    @Test func scrollAnchorPlacesTargetTopBelowHeader() {
        let cases: [(header: CGFloat, container: CGFloat, target: CGFloat)] = [
            (90, 874, 400),
            (80, 330, 250),
            (80, 300, 280)
        ]

        for item in cases {
            let anchorY = CalendarMetrics.scrollAnchorY(
                headerHeight: item.header,
                containerHeight: item.container,
                targetHeight: item.target
            )
            let targetTop = anchorY * (item.container - item.target)

            #expect(abs(targetTop - item.header) < tolerance)
        }
    }

    @Test func scrollAnchorForTargetNotLowerThanContainer() {
        #expect(CalendarMetrics.scrollAnchorY(headerHeight: 90, containerHeight: 300, targetHeight: 300) == 0)
        #expect(CalendarMetrics.scrollAnchorY(headerHeight: 90, containerHeight: 300, targetHeight: 400) == 0)
    }
}
