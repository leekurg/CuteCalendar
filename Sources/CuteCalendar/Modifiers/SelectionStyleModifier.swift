//
//  SelectionStyleModifier.swift
//
//
//  Created by Илья Аникин on 28.03.2024.
//

import SwiftUI

fileprivate struct SelectionStyleModifier: ViewModifier {
    let style: SelectionStyle

    private let edgePadding: CGFloat = 2

    @Environment(\.cuteCalendar.tintColor) var tintColor
    @Environment(\.cuteCalendar.selection.colors) var colors

    func body(content: Content) -> some View {
        content
            .background {
                switch style {
                case .none:
                    Color.clear
                case .edgeAlone:
                    Circle().fill(colors.primary)
                        .padding(edgePadding)
                case .edgeLeft:
                    CapShape(roundedEdge: .leading).fill(colors.secondary)
                        .overlay(alignment: .center) {
                            Circle().fill(colors.primary)
                                .padding(edgePadding)
                        }
                case .edgeRight:
                    CapShape(roundedEdge: .trailing).fill(colors.secondary)
                        .overlay(alignment: .center) {
                            Circle().fill(colors.primary)
                                .padding(edgePadding)
                        }
                case .aloneUnit:
                    Circle().fill(colors.secondary)
                case .middleUnit:
                    CapShape()
                        .fill(colors.secondary)
                case .leftUnit:
                    CapShape(roundedEdge: .leading)
                        .fill(colors.secondary)
                case .rightUnit:
                    CapShape(roundedEdge: .trailing)
                        .fill(colors.secondary)
                }
            }
            .foregroundStyle(style.isEdge ? colors.text : tintColor)
            .fontWeight(style.isEdge ? .bold : nil)
    }
}

extension View {
    func selectionStyle(_ style: SelectionStyle) -> some View {
        self.modifier(SelectionStyleModifier(style: style))
    }
}

#Preview {
    let styles: [SelectionStyle] = [
        .none, .edgeAlone, .edgeLeft, .edgeRight, .aloneUnit, .middleUnit, .leftUnit, .rightUnit
    ]
    // Styles combined the way they appear in a week row.
    let ranges: [[SelectionStyle]] = [
        [.edgeLeft, .middleUnit, .middleUnit, .rightUnit],
        [.leftUnit, .middleUnit, .middleUnit, .edgeRight],
        [.none, .edgeAlone, .none, .aloneUnit]
    ]
    // Square and wide cells.
    let cellSizes = [CGSize(width: 50, height: 50), CGSize(width: 80, height: 40)]

    ScrollView {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(styles, id: \.self) { style in
                HStack(spacing: 16) {
                    Text(String(describing: style))
                        .font(.caption)
                        .frame(width: 90, alignment: .leading)

                    ForEach(cellSizes, id: \.width) { size in
                        Text("12")
                            .frame(width: size.width, height: size.height)
                            .selectionStyle(style)
                            .border(.gray.opacity(0.3))
                    }
                }
            }

            ForEach(cellSizes, id: \.width) { size in
                VStack(spacing: 1) {
                    ForEach(Array(ranges.enumerated()), id: \.offset) { _, row in
                        HStack(spacing: 0) {
                            ForEach(Array(row.enumerated()), id: \.offset) { index, style in
                                Text("\(index + 1)")
                                    .frame(width: size.width, height: size.height)
                                    .selectionStyle(style)
                            }
                        }
                    }
                }
                .padding(.top, 8)
            }
        }
        .padding()
    }
}
