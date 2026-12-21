//
//  DateRow.swift
//  CuteCalendarExample
//
//  Created by Илья Аникин on 21.12.2026.
//

import SwiftUI

/// A list row with a formatted date and an "Edit" button which edits the date in a popover.
struct DateRow: View {
    let title: String?
    @Binding var date: Date

    @State private var isEditing = false

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                if let title {
                    Text(title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Text(date.formatted(date: .long, time: .omitted))
            }

            Spacer()

            Button("Edit") {
                isEditing = true
            }
            // Keeps the swipe actions and the row tap separate from the button.
            .buttonStyle(.borderless)
            .popover(isPresented: $isEditing) {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .padding()
            }
        }
    }
}

#Preview {
    List {
        DateRow(title: "Start", date: .constant(.now))
        DateRow(title: nil, date: .constant(.now))
    }
}
