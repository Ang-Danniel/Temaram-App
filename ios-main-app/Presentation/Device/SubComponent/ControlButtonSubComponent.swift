//
//  ControlButtonSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 09/11/26.
//


import SwiftUI

struct ControlButtonSubComponent: View {
    var icon: String
    var isActive: Bool
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(isActive ? .white : .green)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(isActive ? Color.green : Color.green.opacity(0.2))
                )
        }
    }
}
