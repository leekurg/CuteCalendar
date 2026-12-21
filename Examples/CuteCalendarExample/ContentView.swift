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

    @State var settings = CalendarSettings()

    var body: some View {
        TabView {
            SettingsTab(settings: $settings)
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }

            SelectionTab(startDate: $startDate, endDate: $endDate) {
                isCalendarShowing = .select
            }
            .tabItem {
                Label("Selection", systemImage: "calendar")
            }

            MarksTab(markedDates: $markedDates) {
                isCalendarShowing = .mark
            }
            .tabItem {
                Label("Marks", systemImage: "pin")
            }
        }
        .sheet(item: $isCalendarShowing) { mode in
            NavigationStack {
                CuteCalendarView(
                    presentableDates: settings.presentableDates,
                    selectableDates: settings.selectableDates,
                    selectionStrategy: mode == .select ? .range : .mark,
                    selectionStart: mode == .select ? $startDate : $markedDate,
                    selectionEnd: $endDate,
                    markedDates: markedDates,
                    calendar: .localizedCurrent
                )
                .cuteCalendarConfig { [settings] config in
                    settings.apply(to: &config)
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
