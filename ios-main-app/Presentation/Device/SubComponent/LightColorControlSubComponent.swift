//
//  LightColorControlSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 09/11/26.
//


import SwiftUI

struct LightColorControlSubComponent: View {
    @Binding var lampColor: Color
    
    var body: some View {
        VStack(spacing: 20) {
            Capsule()
                .fill(LinearGradient(gradient: Gradient(colors: [.red, .yellow, .green, .blue, .purple]), startPoint: .leading, endPoint: .trailing))
                .frame(width: 200, height: 20)
                .onTapGesture { lampColor = .blue }
            
            Capsule()
                .fill(LinearGradient(gradient: Gradient(colors: [.white, .yellow, .orange]), startPoint: .leading, endPoint: .trailing))
                .frame(width: 200, height: 20)
                .onTapGesture { lampColor = .orange }
        }
    }
}