//
//  LightAnimationControlSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 09/11/26.
//


import SwiftUI

struct LightAnimationControlSubComponent: View {
    let animations = ["None", "Breathe", "Music", "Circle"]
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(animations, id: \.self) { anim in
                Text(anim)
                    .font(.caption)
                    .foregroundColor(.black)
                    .frame(width: 60, height: 40)
                    .background(Color.white)
                    .cornerRadius(8)
            }
        }
    }
}