//
//  SettingsTab.swift
//  CuteCalendarExample
//
//  Created by Илья Аникин on 21.12.2026.
//

import SwiftUI

/// Main calendar parameters: dates, colors, sizes, labels and animation.
struct SettingsTab: View {
    @Binding var settings: CalendarSettings

    var body: some View {
        NavigationStack {
            List {
                Section("Presented dates") {
                    DateRow(title: "Start", date: $settings.presentableStart)
                    DateRow(title: "End", date: $settings.presentableEnd)
                }

                Section("Selectable dates") {
                    DateRow(title: "Start", date: $settings.selectableStart)
                    DateRow(title: "End", date: $settings.selectableEnd)
                }

                Section("Colors") {
                    ColorPicker("Day numbers", selection: $settings.tintColor)
                    ColorPicker("Selection edges", selection: $settings.selectionPrimaryColor)
                    ColorPicker("Selection range", selection: $settings.selectionSecondaryColor)
                    ColorPicker("Selection edges text", selection: $settings.selectionTextColor)
                    ColorPicker("Mark", selection: $settings.markColor)
                }

                Section("Marks") {
                    Stepper(
                        "Diameter: \(Int(settings.markDiameter))",
                        value: $settings.markDiameter,
                        in: 1...20,
                        step: 1
                    )
                    Stepper(
                        "Top padding: \(Int(settings.markTopPadding))",
                        value: $settings.markTopPadding,
                        in: 0...20,
                        step: 1
                    )
                }

                Section("Layout") {
                    Stepper(
                        "Min month width: \(Int(settings.monthWidth))",
                        value: $settings.monthWidth,
                        in: 200...600,
                        step: 10
                    )
                    Stepper(
                        "Month spacing: \(Int(settings.monthSpacing))",
                        value: $settings.monthSpacing,
                        in: 0...64,
                        step: 4
                    )
                    Stepper(
                        "Max cell height: \(Int(settings.maxCellHeight))",
                        value: $settings.maxCellHeight,
                        in: 35...120,
                        step: 1
                    )
                }

                Section("Selection bar labels") {
                    LabeledContent("Start") {
                        TextField("Start", text: $settings.startLabel)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("End") {
                        TextField("End", text: $settings.endLabel)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section {
                    Toggle("Selection animation", isOn: $settings.isSelectionAnimated)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsTab(settings: .constant(CalendarSettings()))
}
