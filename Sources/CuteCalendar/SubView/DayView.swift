//
//  DayView.swift
//
//
//  Created by Илья Аникин on 27.03.2024.
//

import SwiftUI

struct DayView: View {
    let presentableDay: PresentableDay
    let metrics: CalendarMetrics
    let action: (Date) -> Void

    @Environment(\.cuteCalendar.selection.colors.primary) var selectionColor

    /// Height of the today indicator for the reference day font size.
    private let todayIndicatorHeight: CGFloat = 3
    /// Vertical padding of the day number for the reference day font size.
    private let verticalPadding: CGFloat = 5

    init(day presentebleDay: PresentableDay, metrics: CalendarMetrics, action: @escaping (Date) -> Void) {
        self.presentableDay = presentebleDay
        self.metrics = metrics
        self.action = action
    }

    var body: some View {
        Group {
            switch presentableDay {
            case .regular(let day):
                Text("\(day.date.get(.day))")

            case .nonselectable(let day):
                Text("\(day.date.get(.day))")
                    .opacity(0.5)

            case .empty:
                Text("00").hidden()
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(.vertical, verticalPadding * metrics.decorScale)
        .background {
            ZStack {
                if presentableDay.isMarkedToday {
                    Capsule()
                        .fill(selectionColor)
                        .frame(height: todayIndicatorHeight * metrics.decorScale)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: metrics.cellSize.height)
        .contentShape(.rect)
        .onTapGesture {
            guard presentableDay.isSelectable else { return }
            action(presentableDay.date)
        }
    }
}

#Preview {
    DayView(
        day: .regular(Day(date: .now)),
        metrics: CalendarMetrics(containerSize: .zero, headerHeight: 0, layout: .default, textScale: 1)
    ) { date in
        print("Tap date: \(date.formatted())")
    }
    .border(.red)
}
