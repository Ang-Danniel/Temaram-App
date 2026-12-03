//
//  PresetSummarySubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// Name of the playing preset and the line under it.
struct PresetSummarySubComponent: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.ambiencePresetTitle)
                .foregroundStyle(AmbiencePlayerColor.textDefault)
                .accessibilityAddTraits(.isHeader)

            if let subtitle {
                Text(subtitle)
                    .font(.ambiencePresetSubtitle)
                    .foregroundStyle(AmbiencePlayerColor.textSubtle)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    PresetSummarySubComponent(title: "The Jabodetabek", subtitle: "Recommended for Overtime")
        .padding()
        .background(AmbiencePlayerColor.wall)
}
