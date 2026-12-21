//
//  MarkedDayModifier.swift
//  CuteCalendar
//
//  Created by Илья Аникин on 06.06.2025.
//

import SwiftUI

extension View {
    /// Draws a mark when `isMarked`; mark sizes are multiplied by `scale`.
    func markedDay(_ isMarked: Bool, scale: CGFloat) -> some View {
        modifier(MarkedDayModifier(isMarked: isMarked, scale: scale))
    }

    /// Draws a mark when `isMarked`; mark sizes are multiplied by `scale`.
    func markedDay(scale: CGFloat, _ isMarked: () -> Bool) -> some View {
        modifier(MarkedDayModifier(isMarked: isMarked(), scale: scale))
    }
}

struct MarkedDayModifier: ViewModifier {
    let isMarked: Bool
    /// Scale of the mark relative to the reference day font size.
    let scale: CGFloat
    @Environment(\.cuteCalendar.mark) var mark

    func body(content: Content) -> some View {
        if isMarked {
            content
                .background(alignment: .top) {
                    Circle()
                        .fill(mark.color)
                        .frame(height: CGFloat(mark.diameter) * scale)
                        .padding(.top, CGFloat(mark.topPadding) * scale)
                }
        } else {
            content
        }
    }
}

fileprivate struct ProxyView: View {
    @State var isMarked: Bool = false
    
    var body: some View {
        VStack {
            Text("7")
                .frame(width: 30, height: 40)
                .markedDay(isMarked, scale: 1)
                .border(.gray)
            
            Button("Toggle") {
                withAnimation(.easeInOut) {
                    isMarked.toggle()
                }
            }
        }
    }
}

#Preview {
    ProxyView()
}
