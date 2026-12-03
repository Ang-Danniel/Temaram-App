//
//  PersonalizationHeaderSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Back button above the progress bar. The button keeps its space when hidden,
/// so the title below doesn't jump between questions.
struct PersonalizationHeaderSubComponent: View {
    let showsBackButton: Bool
    let progressIndex: Int
    let progressCount: Int
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.medium))
                    .frame(width: 24, height: 24)
            }
                .accessibilityLabel("Back")
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
                .opacity(showsBackButton ? 1 : 0)
                .disabled(!showsBackButton)
                .accessibilityHidden(!showsBackButton)

            PersonalizationProgressSubComponent(current: progressIndex, count: progressCount)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(spacing: 40) {
        PersonalizationHeaderSubComponent(showsBackButton: false, progressIndex: 0, progressCount: 3, onBack: {})
        PersonalizationHeaderSubComponent(showsBackButton: true, progressIndex: 1, progressCount: 3, onBack: {})
    }
    .padding()
    .frame(maxHeight: .infinity, alignment: .top)
    .background(PersonalizationColor.backgroundTop)
    .environment(\.colorScheme, .dark)
}
