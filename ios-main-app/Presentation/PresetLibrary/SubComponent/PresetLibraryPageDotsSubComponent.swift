//
//  PresetLibraryPageDotsSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Page dots under the carousel, the centred card's dot lit.
struct PresetLibraryPageDotsSubComponent: View {
    let count: Int
    let currentIndex: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index == currentIndex ? PresetLibraryColor.pageDotActive : PresetLibraryColor.pageDotInactive)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: .capsule)
        .animation(.snappy, value: currentIndex)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(currentIndex + 1) of \(count)")
    }
}

#Preview {
    PresetLibraryPageDotsSubComponent(count: 3, currentIndex: 1)
        .padding()
        .background(PresetLibraryColor.backgroundTop)
        .environment(\.colorScheme, .dark)
}
