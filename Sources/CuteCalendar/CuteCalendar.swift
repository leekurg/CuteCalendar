// The Swift Programming Language
// https://docs.swift.org/swift-book

import Foundation
import OrderedCollections
import SwiftUI

// MARK: - View
public struct CuteCalendarView: View {
    @Binding var selectionStart: Date?
    @Binding var selectionEnd: Date?

    @StateObject private var controller: CalendarController
    @State private var headerSize: CGSize = .zero
    @State private var containerSize: CGSize = .zero
    /// Months appear after the initial layout and scroll.
    @State private var isContentVisible = false
    @ScaledMetric(relativeTo: .body) private var scaledDayFontSize: CGFloat = CalendarMetrics.referenceDayFontSize

    private let presentableDates: DateInterval
    private let markedDates: OrderedSet<Date>

    @Environment(\.cuteCalendar.selection.animation) var selectionAnimation
    @Environment(\.cuteCalendar.layout) private var layout

    public init(
        presentableDates: DateInterval,
        selectableDates: DateInterval?,
        selectionStrategy: SelectionStrategy = .range,
        selectionStart: Binding<Date?>,
        selectionEnd: Binding<Date?> = .constant(nil),
        markedDates: OrderedSet<Date> = [],
        calendar: Calendar = .localizedCurrent
    ) {
        self._controller = StateObject(
            wrappedValue: CalendarController(
                selectableDates: selectableDates,
                selectionStrategy: selectionStrategy,
                calendar: calendar
            )
        )
        
        self.presentableDates = presentableDates
        self.markedDates = markedDates
        self._selectionStart = selectionStart
        self._selectionEnd = selectionEnd
    }

    private var metrics: CalendarMetrics {
        CalendarMetrics(
            containerSize: containerSize,
            headerHeight: headerSize.height,
            layout: layout,
            textScale: scaledDayFontSize / CalendarMetrics.referenceDayFontSize
        )
    }

    /// Months are loaded, container and header are measured.
    private var isReadyForInitialScroll: Bool {
        !controller.months.isEmpty && containerSize.height > 0 && headerSize.height > 0
    }

    public var body: some View {
        let metrics = self.metrics

        ScrollView(.vertical) {
            ScrollViewReader { proxy in
                LazyVGrid(
                    columns: metrics.monthGridColumns,
                    spacing: CalendarMetrics.monthRowSpacing,
                    pinnedViews: [.sectionHeaders]
                ) {
                    Section {
                        ForEach(controller.months) { month in
                            MonthView(
                                month: month,
                                selection: controller.selection,
                                selectionStrategy: controller.selectionStrategy,
                                markedDates: markedDates,
                                metrics: metrics,
                                selectDay: controller.selectDate,
                                selectMonth: controller.selectMonth,
                                selectYear: controller.selectYear
                            )
                            .id(month.date.monthId)
                            .opacity(isContentVisible ? 1 : 0)
                        }
                    } header: {
                        CalendarHeader(
                            isSelectionBarVisible: controller.selectionStrategy.isBarRequired,
                            selection: controller.selection,
                            weekdays: controller.weekdays,
                            metrics: metrics
                        )
                        // The header background spans the whole container width, beyond the grid inset.
                        .padding(.horizontal, -CalendarMetrics.horizontalInset)
                        .backgroundSizeReader(size: $headerSize)
                    }
                }
                .padding(.horizontal, CalendarMetrics.horizontalInset)
                .onChange(of: isReadyForInitialScroll) { isReady in
                    guard isReady else { return }

                    let date = controller.selection.start?.firstDayOfMonth()
                    ?? (presentableDates.contains(.now) ? Date() : nil)
                    ?? presentableDates.start.firstDayOfMonth()

                    scrollTo(date, in: proxy)

                    /// Animate opacity after initial scroll was done and transparent content
                    /// is already in the view tree
                    Task { @MainActor
                        let _ = withAnimation(.easeIn(duration: 0.2)) {
                            isContentVisible = true
                        }
                    }
                }
            }
        }
        .onGeometryChange(for: CGSize.self) { geometry in
            geometry.size
        } action: { size in
            containerSize = size
        }
        .backport.scrollIndicatorsMargins(.top, headerSize.height)
        .backport.selectionSensoryFeedback(controller.selection)
        .onChange(of: controller.selection) { selection in
            selectionStart = selection.start
            selectionEnd = selection.end
        }
        .task {
            await controller.setup(
                presenting: presentableDates,
                initialStartDate: selectionStart,
                initialEndDate: selectionEnd,
                selectionAnimation: selectionAnimation
            )
        }
    }
    
    /// Scrolls to the month of given date placing its top right below the pinned header.
    private func scrollTo(_ date: Date?, in proxy: ScrollViewProxy) {
        guard let monthId = date?.monthId else { return }

        let weeks = controller.months
            .first { $0.date.monthId == monthId }
            .map { $0.days.count / Calendar.daysInWeek }
            ?? CalendarMetrics.maxWeeksInMonth

        let anchorY = CalendarMetrics.scrollAnchorY(
            headerHeight: headerSize.height,
            containerHeight: containerSize.height,
            targetHeight: metrics.monthHeight(weeks: weeks)
        )

        proxy.scrollTo(
            monthId,
            anchor: UnitPoint(
                x: 0,
                y: anchorY
            )
        )
    }
}

//swiftlint: disable force_unwrapping
fileprivate struct ProxyView: View {
    let presentableDates = DateInterval(
        start: Date("01 01 2024")!,
        end: Date("26 05 2024")!
    )
    let selectableDates = DateInterval(
        start: Date("03 01 2024")!,
        end: Date("20 03 2024 22:23")!
    )
    @State var marked: OrderedSet<Date> = [
        Date("01 03 2024")!,
        Date("04 03 2024")!,
        Date("06 03 2024")!,
        Date("07 03 2024")!,
        Date("09 03 2024")!
    ]

    @State var selectionStart: Date? = Date("13 03 2024")!
    @State var selectionEnd: Date? = Date("20 03 2024")!

    var body: some View {
        NavigationStack {
            CuteCalendarView(
                presentableDates: presentableDates,
                selectableDates: selectableDates,
                selectionStrategy: .range,
                selectionStart: $selectionStart,
                selectionEnd: $selectionEnd,
                markedDates: marked
            )
            .cuteCalendarConfig { config in
                config.selection.colors = .init(
                    primary: .orange,
                    secondary: .brown.opacity(0.2),
                    text: .white
                )
            }
            .navigationTitle("Choose date")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onChange(of: selectionStart) { value in
            print("start: \(value?.humanString ?? "-")")
        }
        .onChange(of: selectionEnd) { value in
            print("end: \(value?.humanString ?? "-")")
        }
    }
}

#Preview {
    ProxyView()
        .preferredColorScheme(.dark)
}
