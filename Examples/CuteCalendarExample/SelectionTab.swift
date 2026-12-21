//
//  SelectionTab.swift
//  CuteCalendarExample
//
//  Created by Илья Аникин on 21.12.2026.
//

import SwiftUI

/// The selected dates range: its start and end, each can be edited or removed.
struct SelectionTab: View {
    @Binding var startDate: Date?
    @Binding var endDate: Date?
    /// Opens the calendar in the selection mode.
    let openCalendar: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if startDate == nil, endDate == nil {
                    Button("Select", action: openCalendar)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                } else {
                    datesList
                }
            }
            .navigationTitle("Selection")
        }
    }

    private var datesList: some View {
        List {
            if let start = startDate {
                // Keeps the last value while the row disappears after removal.
                DateRow(title: "Start", date: Binding(get: { startDate ?? start }, set: { startDate = $0 }))
                    .swipeActions {
                        Button("Delete", role: .destructive) {
                            startDate = nil
                        }
                    }
            }

            if let end = endDate {
                DateRow(title: "End", date: Binding(get: { endDate ?? end }, set: { endDate = $0 }))
                    .swipeActions {
                        Button("Delete", role: .destructive) {
                            endDate = nil
                        }
                    }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button(action: openCalendar) {
                Text("Select")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding()
        }
    }
}

#Preview("Empty") {
    SelectionTab(startDate: .constant(nil), endDate: .constant(nil)) {}
}

#Preview("Selected") {
    SelectionTab(
        startDate: .constant(.now),
        endDate: .constant(Calendar.current.date(byAdding: .day, value: 5, to: .now))
    ) {}
}
