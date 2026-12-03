//
//  LightBeamSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 09/11/26.
//


import SwiftUI

struct LightBeamSubComponent: View {
    var lampColor: Color
    
    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: [lampColor.opacity(0.3), Color.clear]),
            startPoint: .top,
            endPoint: .bottom
        )
        .mask(
            Path { path in
                path.move(to: CGPoint(x: 75, y: 100))
                path.addLine(to: CGPoint(x: 10, y: 600))
                path.addLine(to: CGPoint(x: 140, y: 600))
                path.closeSubpath()
            }
        )
        .ignoresSafeArea()
    }
}