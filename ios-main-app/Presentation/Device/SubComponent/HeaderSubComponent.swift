//
//  HeaderSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 09/11/26.
//


import SwiftUI

struct HeaderSubComponent: View {
    var mode: DeviceControlMode
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Device Control")
                .font(.title2)
                .foregroundColor(.white)
            Text(mode == .volume || mode == .equalizer ? "Speaker" : "Light")
                .font(.title2.bold())
                .foregroundColor(.white)
            
            Text(subtitle(for: mode))
                .font(.subheadline)
                .foregroundColor(.gray)
                .padding(.top, 16)
        }
    }
    
    private func subtitle(for mode: DeviceControlMode) -> String {
        switch mode {
        case .volume: return "Adjust your\nspeaker loudness\nto fit the Ambience"
        case .equalizer: return "Shape your\nsound frequencies\nto match your room's\nambience"
        case .lightColor, .lightAnimation: return "Choose light\ncolors to\nfit your mood."
        }
    }
}