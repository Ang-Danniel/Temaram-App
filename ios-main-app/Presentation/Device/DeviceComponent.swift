//
//  DeviceComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 09/11/26.
//


import SwiftUI

struct DeviceComponent: View {
    @State private var selectedMode: DeviceControlMode = .volume
    @State private var lampColor: Color = .yellow
    @State private var volumeLevel: CGFloat = 0.6
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            HStack(alignment: .top, spacing: 0) {
                // Sisi Kiri: Panel Kontrol Dinamis
                VStack(alignment: .leading) {
                    HeaderSubComponent(mode: selectedMode)
                        .padding(.top, 40)
                    
                    Spacer()
                    
                    // Konten Dinamis dengan Animasi Transisi
                    Group {
                        switch selectedMode {
                        case .volume:
                            VolumeControlSubComponent(level: $volumeLevel)
                        case .equalizer:
                            EqualizerControlSubComponent()
                        case .lightColor:
                            LightColorControlSubComponent(lampColor: $lampColor)
                        case .lightAnimation:
                            LightAnimationControlSubComponent()
                        }
                    }
                    .transition(.asymmetric(insertion: .move(edge: .leading).combined(with: .opacity),
                                            removal: .opacity))
                    .id(selectedMode) 
                    
                    Spacer()
                }
                .padding(.leading, 30)
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Sisi Kanan: Visual Device 3D & Tombol
                ZStack {
                    LightBeamSubComponent(lampColor: lampColor)
                    
                    VStack {
                        LampSubComponent(lampColor: lampColor)
                        
                        Spacer()
                        
                        Image("device") // Asset device.png
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120)
                            .padding(.bottom, 40)
                    }
                    
                    FloatingControlsSubComponent(selectedMode: $selectedMode)
                        .padding(.trailing, 60) 
                }
                .frame(width: 150)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: selectedMode)
        .animation(.easeInOut(duration: 0.3), value: lampColor)
    }
}

#Preview {
    DeviceComponent()
}
