//
//  VolumeControlSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 09/11/26.
//


import SwiftUI

struct VolumeControlSubComponent: View {
    @Binding var level: CGFloat
    
    var body: some View {
        VStack {
            ZStack(alignment: .bottom) {
                Capsule()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 40, height: 250)
                
                Capsule()
                    .fill(Color.green)
                    .frame(width: 40, height: 250 * level)
            }
            
            Image(systemName: "speaker.wave.3.fill")
                .foregroundColor(.green)
                .padding(.top, 16)
            Text("Volume")
                .font(.caption)
                .foregroundColor(.white)
        }
        .padding(.leading, 20)
    }
}