//
//  Environment+.swift
//
//
//  Created by Илья Аникин on 27.03.2024.
//

import SwiftUI

public extension View {
    /// Overrides ``CuteCalendar`` config.
    func cuteCalendarConfig(
        _ mutation: @escaping (inout CuteCalendarConfig) -> Void
    ) -> some View {
        transformEnvironment(\.cuteCalendar) { config in
            mutation(&config)
        }
    }
    
    /// Overrides text `foregroundColor` for underling **CuteCalendar**.
    func cuteTintColor(_ color: Color?) -> some View {
        environment(\.cuteCalendar.tintColor, color ?? .primary)
    }
    
    /// Overrides color of selection marks for underling **CuteCalendar**.
    func cuteSelectionColors(
        primary: Color? = nil,
        secondary: Color? = nil,
        text: Color? = nil
    ) -> some View {
        transformEnvironment(\.cuteCalendar.selection.colors) { colors in
            if let primary {
                colors.primary = primary
            }
            if let secondary {
                colors.secondary = secondary
            }
            if let text {
                colors.text = text
            }
        }
    }
    
    /// Overrides color of selection marks for underling **CuteCalendar**.
    func cuteSelectionAnimation(_ animation: Animation?) -> some View {
        environment(\.cuteCalendar.selection.animation, animation)
    }

    /// Overrides labels for **CuteCalendar** sections `Start date` and `End date`.
    func cuteLabels(start: LocalizedStringKey, end: LocalizedStringKey) -> some View {
        environment(\.cuteCalendar.labels, .init(start: start, end: end))
    }
    
    /// Overrides mark style for **CuteCalendar**.
    func cuteMarks(
        color: Color? = nil,
        diameter: Double? = nil,
        topPadding: Double? = nil
    ) -> some View {
        transformEnvironment(\.cuteCalendar.mark) { mark in
            if let color {
                mark.color = color
            }
            if let diameter {
                mark.diameter = diameter
            }
            if let topPadding {
                mark.topPadding = topPadding
            }
        }
    }
}

extension EnvironmentValues {
    @Entry var cuteCalendar: CuteCalendarConfig = .default
}

public struct CuteCalendarConfig {
    public var tintColor: Color
    public var selection: Selection
    public var labels: Labels
    public var mark: Mark
    public var layout: Layout
    
    static var `default`: Self {
        Self(
            tintColor: .primary,
            selection: .default,
            labels: .default,
            mark: .default,
            layout: .default
        )
    }
    
    public struct Selection {
        public var colors: Colors
        public var animation: Animation?
        
        static var `default`: Self {
            Self(colors: .default, animation: nil)
        }
        
        public init(colors: Colors, animation: Animation? = nil) {
            self.colors = colors
            self.animation = animation
        }
        
        public struct Colors {
            public var primary: Color
            public var secondary: Color
            public var text: Color
            
            static var `default`: Self {
                Self(
                    primary: .blue,
                    secondary: .gray.opacity(0.3),
                    text: .white
                )
            }
            
            public init(primary: Color, secondary: Color, text: Color) {
                self.primary = primary
                self.secondary = secondary
                self.text = text
            }
        }
    }
    
    public struct Labels {
        public var start: LocalizedStringKey
        public var end: LocalizedStringKey
        
        static var `default`: Self {
            Self(start: "***", end: "***")
        }
        
        public init(start: LocalizedStringKey, end: LocalizedStringKey) {
            self.start = start
            self.end = end
        }
    }
    
    /// Style of marked dates.
    ///
    /// `diameter` and `topPadding` are set for the reference day font size (17 pt)
    /// and scale proportionally with the adaptive day font size; in compact cells they shrink.
    public struct Mark {
        public var color: Color
        public var diameter: Double
        public var topPadding: Double
        
        static var `default`: Self {
            Self(color: .red, diameter: 5, topPadding: 5)
        }
        
        public init(color: Color, diameter: Double, topPadding: Double) {
            self.color = color
            self.diameter = diameter
            self.topPadding = topPadding
        }
    }

    /// Layout of months and day cells.
    public struct Layout {
        /// Minimal width of a month.
        ///
        /// A row holds as many months as fit into the container width, months stretch to fill the row.
        /// With default values a row holds 1 month on iPhone in portrait, 2 on iPad in portrait
        /// and 3 on iPad in landscape.
        public var monthWidth: CGFloat
        /// Horizontal spacing between months in a row.
        public var monthSpacing: CGFloat
        /// Upper bound of a day cell height.
        ///
        /// The cell height is computed to fit a whole month on the screen
        /// and never exceeds the cell width.
        public var maxCellHeight: CGFloat

        static var `default`: Self {
            Self(monthWidth: 330, monthSpacing: 24, maxCellHeight: 64)
        }

        public init(monthWidth: CGFloat, monthSpacing: CGFloat, maxCellHeight: CGFloat) {
            self.monthWidth = monthWidth
            self.monthSpacing = monthSpacing
            self.maxCellHeight = maxCellHeight
        }
    }
}
