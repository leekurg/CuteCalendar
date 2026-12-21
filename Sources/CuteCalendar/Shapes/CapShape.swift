//
//  CapShape.swift
//
//
//  Created by Илья Аникин on 28.03.2024.
//

import SwiftUI

/// A horizontal band with an optionally rounded end.
///
/// The band height equals to the smaller side of the rect, the band is centered vertically.
/// A rounded end is a half circle centered at the rect's horizontal center,
/// a flat end reaches the rect's edge. Without a rounded edge the shape is a flat band.
struct CapShape: Shape {
    /// An end of the band to round.
    ///
    /// The shape is drawn in its own left-to-right coordinates and does not flip
    /// for right-to-left layout: `leading` is always the left end, `trailing` is always the right end.
    enum RoundingEdge {
        case leading
        case trailing
    }

    /// The rounded end, **nil** for a flat band.
    var roundedEdge: RoundingEdge?

    func path(in rect: CGRect) -> Path {
        let isLeadingRounded = roundedEdge == .leading
        let isTrailingRounded = roundedEdge == .trailing

        let radius = min(rect.width, rect.height) / 2
        let top = rect.midY - radius
        let bottom = rect.midY + radius
        let left = isLeadingRounded ? rect.midX : rect.minX
        let right = isTrailingRounded ? rect.midX : rect.maxX

        var path = Path()

        path.move(to: CGPoint(x: left, y: top))
        path.addLine(to: CGPoint(x: right, y: top))

        if isTrailingRounded {
            path.addArc(
                center: CGPoint(x: right, y: rect.midY),
                radius: radius,
                startAngle: .degrees(-90),
                endAngle: .degrees(90),
                clockwise: false
            )
        } else {
            path.addLine(to: CGPoint(x: right, y: bottom))
        }

        path.addLine(to: CGPoint(x: left, y: bottom))

        if isLeadingRounded {
            path.addArc(
                center: CGPoint(x: left, y: rect.midY),
                radius: radius,
                startAngle: .degrees(90),
                endAngle: .degrees(270),
                clockwise: false
            )
        }

        path.closeSubpath()

        return path
    }
}

#Preview {
    VStack(spacing: 20) {
        // Square cells
        HStack(spacing: 0) {
            CapShape(roundedEdge: .leading).fill(.red)
            CapShape().fill(.orange)
            CapShape(roundedEdge: .trailing).fill(.red)
        }
        .frame(width: 150, height: 50)
        .border(.gray)

        // Wide cells
        HStack(spacing: 0) {
            CapShape(roundedEdge: .leading).fill(.red)
            CapShape().fill(.orange)
            CapShape(roundedEdge: .trailing).fill(.red)
        }
        .frame(width: 240, height: 40)
        .border(.gray)

        // Tall cells
        HStack(spacing: 0) {
            CapShape(roundedEdge: .leading).fill(.red)
            CapShape().fill(.orange)
            CapShape(roundedEdge: .trailing).fill(.red)
        }
        .frame(width: 120, height: 80)
        .border(.gray)
    }
    .border(.cyan)
}
