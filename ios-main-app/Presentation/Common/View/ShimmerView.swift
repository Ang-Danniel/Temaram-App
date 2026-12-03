//
//  ShimmerView.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//


import SwiftUI

struct ShimmerView: View {
    var width: CGFloat? = nil
    var height: CGFloat? = nil
    var cornerRadius: CGFloat = 0
    var baseColor: Color = Color.gray.opacity(0.25)
    var highlightColor: Color = Color.white.opacity(0.4)

    @State private var phase: CGFloat = -1.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let containerWidth = geo.size.width

            Rectangle()
                .fill(baseColor)
                .overlay(
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.clear, highlightColor, .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .rotationEffect(.degrees(25))
                        .offset(x: phase * containerWidth * 1.5)
                        // Reduce Motion: no sweep, the base pulses instead.
                        .opacity(reduceMotion ? 0 : 1)
                )
                .opacity(reduceMotion && phase > 0 ? 0.5 : 1)
                .clipped()
        }
        .frame(width: width, height: height)
        .frame(maxWidth: width == nil ? .infinity : nil, maxHeight: height == nil ? .infinity : nil)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .onAppear {
            withAnimation(
                reduceMotion
                    ? .easeInOut(duration: 1).repeatForever(autoreverses: true)
                    : .linear(duration: 1.5).repeatForever(autoreverses: false)
            ) {
                phase = 1.0
            }
        }
    }
}

#Preview {
    ShimmerView()
}
