//
//  FloatingControlsSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 09/11/26.
//


import SwiftUI

struct FloatingControlsSubComponent: View {
    @Binding var selectedMode: DeviceControlMode
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            // Barisan Kiri (Light Controls)
            HStack(spacing: 40) {
                ControlButtonSubComponent(icon: "power", isActive: selectedMode == .lightColor) {
                    selectedMode = .lightColor
                }
                ControlButtonSubComponent(icon: "light.max", isActive: selectedMode == .lightAnimation) {
                    selectedMode = .lightAnimation
                }
            }
            
            // Barisan Bawah (Speaker Controls)
            HStack(spacing: 40) {
                ControlButtonSubComponent(icon: "speaker.wave.3.fill", isActive: selectedMode == .volume) {
                    selectedMode = .volume
                }
                ControlButtonSubComponent(icon: "slider.vertical.3", isActive: selectedMode == .equalizer) {
                    selectedMode = .equalizer
                }
            }
            Spacer()
        }
    }
}