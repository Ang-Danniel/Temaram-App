//
//  DevicePanelItemCardSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 08/11/26.
//
import SwiftUI

struct DevicePanelItemCard: View {
    let icon: String
    let name: String
    @State var isDeviceOn: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(isDeviceOn ? .indigo : .white.opacity(0.5))
                .frame(width: 44, height: 44)
                .background(isDeviceOn ? Color.indigo.opacity(0.2) : Color.white.opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(isDeviceOn ? "Active" : "Off")
                    .font(.caption)
                    .foregroundStyle(isDeviceOn ? .indigo : .white.opacity(0.6))
            }
            
            Spacer()
            
            Toggle("", isOn: $isDeviceOn)
                .labelsHidden()
                .tint(.indigo)
        }
        .padding()
        .background(Color.black.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
