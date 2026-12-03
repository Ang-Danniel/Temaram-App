//
//  EqualizerControlSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 09/11/26.
//


import SwiftUI

struct EqualizerControlSubComponent: View {
    var body: some View {
        VStack {
            HStack(spacing: 16) {
                ForEach(0..<3) { i in
                    ZStack(alignment: .bottom) {
                        Capsule()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 6, height: 250)
                        
                        Capsule()
                            .fill(Color.white)
                            .frame(width: 6, height: CGFloat.random(in: 100...200))
                        
                        Circle()
                            .fill(Color.green)
                            .frame(width: 16, height: 16)
                            .offset(y: -CGFloat.random(in: 100...200))
                    }
                }
            }
            
            Image(systemName: "slider.vertical.3")
                .foregroundColor(.green)
                .padding(.top, 16)
            Text("Equalizer")
                .font(.caption)
                .foregroundColor(.white)
        }
        .padding(.leading, 20)
    }
}