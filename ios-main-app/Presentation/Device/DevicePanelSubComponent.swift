//
//  DevicePanelSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 06/11/26.
//


//
//  DevicePanelSubComponent.swift
//  ios-main-app
//

import SwiftUI

struct DevicePanelSubComponent: View {
    @Binding var isOpen: Bool
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // Efek background kaca blur ala iOS
            Rectangle()
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                // Header Panel
                HStack {
                    Text("Smart Devices")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            isOpen = false
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white.opacity(0.5))
                            .symbolRenderingMode(.hierarchical)
                    }
                }
                .padding(.top, 40)
                
                // Device List
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        DevicePanelItemCard(
                            icon: "lightbulb.fill", name: "Ambient Lamp", isDeviceOn: true)
                        DevicePanelItemCard(
                            icon: "air.purifier.fill", name: "Diffuser", isDeviceOn: false)
                        DevicePanelItemCard(
                            icon: "curtains.closed", name: "Smart Blinds", isDeviceOn: false)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        // Shadow memberi efek melayang (depth)
        .shadow(color: .black.opacity(0.3), radius: 10, x: -5, y: 0)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        HStack {
            Spacer()
            DevicePanelSubComponent(isOpen: .constant(true))
                .frame(width: 300)
        }
    }
}
