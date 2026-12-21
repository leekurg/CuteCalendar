//
//  ContentView.swift
//  CuteCalendarExample
//
//  Created by Илья Аникин on 19.02.2026.
//

import CuteCalendar
import OrderedCollections
import SwiftUI

struct ContentView: View {
    @State var startDate: Date?
    @State var endDate: Date?
    
    @State var markedDate: Date?
    @State var markedDates: OrderedSet<Date> = []
    
    @State var isCalendarShowing: CalendarSelectMode?

    /// 12 months around today: 6 before the current month, the current one and 5 after.
    private static let presentableDates: DateInterval = {
        let calendar = Calendar.current
        let currentMonth = Date.now.firstDayOfMonth(calendar: calendar) ?? .now
        let start = calendar.date(byAdding: .month, value: -6, to: currentMonth) ?? currentMonth
        let end = calendar.date(byAdding: DateComponents(month: 12, second: -1), to: start) ?? start

        return DateInterval(start: start, end: end)
    }()

    /// The same 12 months without the first and the last one.
    private static let selectableDates: DateInterval = {
        let calendar = Calendar.current
        let yearStart = presentableDates.start
        let start = calendar.date(byAdding: .month, value: 1, to: yearStart) ?? yearStart
        let end = calendar.date(byAdding: DateComponents(month: 11, second: -1), to: yearStart) ?? yearStart

        return DateInterval(start: start, end: end)
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            selecting
            
            Divider()
            
            marking
        }
        .padding(.horizontal)
        .sheet(item: $isCalendarShowing) { mode in
            NavigationStack {
                CuteCalendarView(
                    presentableDates: Self.presentableDates,
                    selectableDates: Self.selectableDates,
                    selectionStrategy: mode == .select ? .range : .mark,
                    selectionStart: mode == .select ? $startDate : $markedDate,
                    selectionEnd: $endDate,
                    markedDates: markedDates,
                    calendar: .localizedCurrent
                )
                .cuteTintColor(.indigo)
                .cuteSelectionColors(
                    primary: .orange,
                    secondary: .brown.opacity(0.2),
                    text: .white
                )
                .cuteMarks(color: .red, diameter: 7, topPadding: 3)
                .cuteSelectionAnimation(.easeInOut(duration: 0.2))
                .cuteCalendarConfig { config in
                    config.labels = .init(start: "-", end: "-")
                }
                .navigationTitle(mode == .select ? "Select dates" : "Mark dates")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Close") {
                            isCalendarShowing = nil
                        }
                    }
                }
            }
            .onChange(of: markedDate) { date in
                if mode == .mark, let date {
                    handleSelectedMark(date)
                }
            }
            .modifier(CalendarSheetSizing())
        }
    }
    
    private var selecting: some View {
        VStack(spacing: 0) {
            VStack {
                VStack(alignment: .leading) {
                    Text("Selected dates:").font(.title2)
                    Text("Start: \(startDate?.formatted(date: .numeric, time: .standard) ?? "-")")
                    Text("End: \(endDate?.formatted(date: .numeric, time: .standard) ?? "-")")
                }
            }

            Button("Select") {
                isCalendarShowing = .select
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
        }
    }
    
    private var marking: some View {
        VStack(spacing: 0) {
            VStack {
                VStack(alignment: .leading) {
                    Text("Marked dates:").font(.title2)
                    
                    ScrollView(showsIndicators: false) {
                        ForEach(markedDates, id: \.humanString) { date in
                            Text("- \(date.formatted(date: .numeric, time: .standard))")
                        }
                    }
                    .frame(maxHeight: 100)
                }
                
            }
            
            Button("Mark") {
                isCalendarShowing = .mark
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
        }
    }
    
    private func handleSelectedMark(_ date: Date) {
        if markedDates.contains(date) {
            markedDates.remove(date)
        } else {
            markedDates.append(date)
        }
    }
}

/// Presents the calendar sheet in page size on iOS 18 and later, keeps the default sizing otherwise.
fileprivate struct CalendarSheetSizing: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 18, *) {
            content.presentationSizing(.page)
        } else {
            content
        }
    }
}

enum CalendarSelectMode: String, Identifiable {
    case select
    case mark
    
    var id: String { rawValue }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
