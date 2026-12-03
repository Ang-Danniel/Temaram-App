//
//  AutomationHintSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import SwiftUI

/// "click here to create automation": a bubble pointing down at the alarm
/// clock, with a close button on its corner.
///
/// Drawn at its 127 × 70 pt design size; the bubble's tip is at (57.5, 70).
/// The whole scene scales it, so the text uses a fixed size like the clock.
struct AutomationHintSubComponent: View {
    /// The bubble was tapped: the same as tapping the clock.
    var onTap: () -> Void
    var onClose: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isFloating = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            Button(action: onTap) {
                Text("click here to\ncreate automation")
                    .font(.ambienceAutomationHint)
                    .tracking(0.06)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .padding(.top, 10)
                    .frame(width: 115, height: 58, alignment: .top)
                    .background { bubble }
                    .contentShape(AutomationHintBubbleShape())
            }
            .buttonStyle(.plain)
            .offset(y: 12)
            .accessibilityLabel("Create an automation")
            .accessibilityHint("Opens your schedule")

            Button(action: onClose) {
                Image(systemName: "xmark.circle.fill")
                    .resizable()
                    .foregroundStyle(AmbiencePlayerColor.hintClose)
                    .frame(width: 20, height: 20)
                    // Small on screen, so the tappable area reaches past it.
                    .contentShape(.circle.inset(by: -10))
            }
            .buttonStyle(.plain)
            .offset(x: 107)
            .accessibilityLabel("Close tip")
        }
        .frame(width: 127, height: 70, alignment: .topLeading)
        // A slow bob, so the eye catches it.
        .offset(y: isFloating ? -2 : 0)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                isFloating = true
            }
        }
    }

    private var bubble: some View {
        let shape = AutomationHintBubbleShape()
        return shape
            .fill(AmbiencePlayerColor.borderDefault.opacity(0.5))
            // A 1 pt line inside the edge: the 2 pt stroke is half clipped.
            .overlay { shape.stroke(AmbiencePlayerColor.borderDefault, lineWidth: 2) }
            .clipShape(shape)
    }
}

/// The hint's bubble: a rounded box with a tip pointing down from its middle.
/// Traced from the 115 × 58 pt design and stretched to fit `rect`.
struct AutomationHintBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scaleX = rect.width / 115, scaleY = rect.height / 58
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * scaleX, y: rect.minY + y * scaleY)
        }

        var path = Path()
        path.move(to: point(107, 0))
        path.addQuadCurve(to: point(115, 8), control: point(115, 0))
        path.addLine(to: point(115, 38))
        path.addQuadCurve(to: point(107, 46), control: point(115, 46))
        path.addLine(to: point(67.24, 46))
        path.addQuadCurve(to: point(65.51, 47), control: point(66.52, 46))
        path.addLine(to: point(59.73, 57))
        // The rounded tip.
        path.addQuadCurve(to: point(56.27, 57), control: point(57.5, 59.6))
        path.addLine(to: point(50.49, 47))
        path.addQuadCurve(to: point(48.76, 46), control: point(50.14, 46))
        path.addLine(to: point(8, 46))
        path.addQuadCurve(to: point(0, 38), control: point(0, 46))
        path.addLine(to: point(0, 8))
        path.addQuadCurve(to: point(8, 0), control: point(0, 0))
        path.closeSubpath()
        return path
    }
}

#Preview {
    AutomationHintSubComponent(onTap: {}, onClose: {})
        .padding(40)
        .background(AmbiencePlayerColor.wall)
}
