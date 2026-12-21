//
//  CapShapeTests.swift
//  CuteCalendar
//
//  Created by Илья Аникин on 21.12.2026.
//

import SwiftUI
import Testing
@testable import CuteCalendar

struct CapShapeTests {
    private let wideRect = CGRect(x: 0, y: 0, width: 80, height: 40)

    private func isClose(_ lhs: CGRect, _ rhs: CGRect, tolerance: CGFloat = 0.001) -> Bool {
        abs(lhs.minX - rhs.minX) < tolerance
            && abs(lhs.minY - rhs.minY) < tolerance
            && abs(lhs.width - rhs.width) < tolerance
            && abs(lhs.height - rhs.height) < tolerance
    }

    @Test func squareWithRoundedTrailingMatchesOriginalCap() {
        let rect = CGRect(x: 0, y: 0, width: 50, height: 50)
        let path = CapShape(roundedEdge: .trailing).path(in: rect)

        #expect(isClose(path.boundingRect, rect))
        // Flat left corner is filled, right corner is rounded off.
        #expect(path.contains(CGPoint(x: 1, y: 1)))
        #expect(!path.contains(CGPoint(x: 49, y: 1)))
    }

    @Test func flatBandFillsWideRect() {
        let path = CapShape().path(in: wideRect)

        #expect(isClose(path.boundingRect, wideRect))
    }

    @Test func flatBandInTallRectIsCenteredWithWidthHeight() {
        let path = CapShape().path(in: CGRect(x: 0, y: 0, width: 40, height: 80))

        #expect(isClose(path.boundingRect, CGRect(x: 0, y: 20, width: 40, height: 40)))
    }

    @Test func roundedTrailingEndIsCenteredInCell() {
        let path = CapShape(roundedEdge: .trailing).path(in: wideRect)

        #expect(isClose(path.boundingRect, CGRect(x: 0, y: 0, width: 60, height: 40)))
    }

    @Test func roundedLeadingEndIsCenteredInCell() {
        let path = CapShape(roundedEdge: .leading).path(in: wideRect)

        #expect(isClose(path.boundingRect, CGRect(x: 20, y: 0, width: 60, height: 40)))
    }

    @Test func respectsRectOrigin() {
        let rect = CGRect(x: 10, y: 5, width: 80, height: 40)
        let path = CapShape().path(in: rect)

        #expect(isClose(path.boundingRect, rect))
    }
}
