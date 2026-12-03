//
//  LampSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 09/11/26.
//


import SwiftUI

struct LampSubComponent: View {
    var lampColor: Color
    
    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.gray)
                .frame(width: 2, height: 60)
            
            Image(systemName: "lightbulb.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 40)
                .foregroundStyle(lampColor)
                .shadow(color: lampColor.opacity(0.8), radius: 20, x: 0, y: 15)
                .shadow(color: lampColor.opacity(0.5), radius: 40, x: 0, y: 25)
        }
    }
}