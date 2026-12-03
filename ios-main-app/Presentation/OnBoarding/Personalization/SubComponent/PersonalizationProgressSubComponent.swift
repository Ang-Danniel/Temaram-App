//
//  PersonalizationProgressSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Segmented progress: the current question is a long teal bar, the others short dashes.
struct PersonalizationProgressSubComponent: View {
    let current: Int
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? PersonalizationColor.progressActive : PersonalizationColor.progressInactive)
                    .frame(width: index == current ? 64 : 12, height: 4)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Question \(current + 1) of \(count)")
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 16) {
        PersonalizationProgressSubComponent(current: 0, count: 3)
        PersonalizationProgressSubComponent(current: 1, count: 3)
        PersonalizationProgressSubComponent(current: 2, count: 3)
    }
    .padding()
    .background(PersonalizationColor.backgroundTop)
}
