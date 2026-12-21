//
//  MarksTab.swift
//  CuteCalendarExample
//
//  Created by Илья Аникин on 21.12.2026.
//

import OrderedCollections
import SwiftUI

/// Marked dates, each can be edited or removed.
struct MarksTab: View {
    @Binding var markedDates: OrderedSet<Date>
    /// Opens the calendar in the marking mode.
    let openCalendar: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if markedDates.isEmpty {
                    Button("Mark", action: openCalendar)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                } else {
                    datesList
                }
            }
            .navigationTitle("Marks")
        }
    }

    private var datesList: some View {
        List {
            // Rows are identified by position, so editing a date keeps its row and popover.
            ForEach(Array(markedDates.enumerated()), id: \.offset) { _, date in
                DateRow(title: nil, date: binding(for: date))
                    .swipeActions {
                        Button("Delete", role: .destructive) {
                            markedDates.remove(date)
                        }
                    }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button(action: openCalendar) {
                Text("Mark")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding()
        }
    }

    /// Replaces `date` with an edited value at the same position.
    ///
    /// If the edited value is already marked, the two marks merge into one.
    private func binding(for date: Date) -> Binding<Date> {
        Binding(
            get: { date },
            set: { newDate in
                guard let index = markedDates.firstIndex(of: date) else { return }

                markedDates.remove(at: index)
                _ = markedDates.insert(newDate, at: index)
            }
        )
    }
}

#Preview("Empty") {
    MarksTab(markedDates: .constant([])) {}
}

#Preview("Marked") {
    MarksTab(
        markedDates: .constant([
            .now,
            Calendar.current.date(byAdding: .day, value: 3, to: .now) ?? .now
        ])
    ) {}
}
