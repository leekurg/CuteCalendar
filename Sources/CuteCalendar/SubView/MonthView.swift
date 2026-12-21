//
//  MonthView.swift
//  CuteCalendar
//
//  Created by Илья Аникин on 17.02.2026.
//

import OrderedCollections
import SwiftUI

struct MonthView: View {
    let month: Month
    let selection: DateIntervalSelection
    let selectionStrategy: SelectionStrategy
    let markedDates: OrderedSet<Date>
    let metrics: CalendarMetrics
    let selectDay: (Date) -> Void
    let selectMonth: (Date) -> Void
    let selectYear: (Date) -> Void

    var body: some View {
        VStack(spacing: CalendarMetrics.titleSpacing) {
            Header(
                month: month,
                fontSize: metrics.titleFontSize,
                onMonthTap: selectMonth,
                onYearTap: selectYear
            )

            LazyVGrid(columns: metrics.dayColumns, spacing: 0) {
                ForEach(month.days) { day in
                    DayView(day: day, metrics: metrics, action: selectDay)
                        .markedDay(scale: metrics.decorScale) {
                            !day.isEmpty && markedDates.contains(day.date)
                        }
                        .selectionStyle(
                            day.isSelectable
                                ? selectionStrategy.style(for: day.date, in: selection)
                                : .none
                        )
                        .padding(.bottom, CalendarMetrics.rowGap)
                }
            }
            .font(.system(size: metrics.dayFontSize).monospacedDigit())
        }
    }
}

fileprivate struct Header: View {
    let month: Month
    let fontSize: CGFloat
    let onMonthTap: (Date) -> Void
    let onYearTap: (Date) -> Void

    var body: some View {
        HStack(spacing: 5) {
            Text("\(month.date.localizedMonthName.capitalizedFirst),")
                .onTapGesture {
                    onMonthTap(month.date)
                }

            Text(month.date.yearName)
                .onTapGesture {
                    onYearTap(month.date)
                }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .font(.system(size: fontSize, weight: .semibold))
    }
}

fileprivate extension String {
    var capitalizedFirst: String {
        self.prefix(1).capitalized + self.dropFirst()
    }
}

// swiftlint: disable force_unwrapping
fileprivate struct ProxyView: View {
    let metrics = CalendarMetrics(containerSize: .zero, headerHeight: 0, layout: .default, textScale: 1)

    let month: Month = Month(
        Date("02 02 2026")!,
        selectableDates: DateInterval(
            start: Date("01 02 2026 00:00")!, end: Date("28 02 2026 23:59")!
        )
    )!

    @State var selection: DateIntervalSelection = .init()
    let strategy: SelectionStrategy = .range

    var body: some View {
        MonthView(
            month: month,
            selection: selection,
            selectionStrategy: strategy,
            markedDates: [],
            metrics: metrics,
            selectDay: { date in
                withAnimation(.easeInOut(duration: 0.2)) {
                    selection = strategy.select(date, in: selection)
                }

                print("selection: \(selection)")
            },
            selectMonth: { print("selected month: \($0.humanString)") },
            selectYear: { print("selected year: \($0.humanString)") }
        )
        .padding(.horizontal, CalendarMetrics.horizontalInset)
    }
}

#Preview {
    ProxyView()
        .preferredColorScheme(.dark)
}
