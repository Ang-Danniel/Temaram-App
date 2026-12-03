//
//  PersonalizationGreetingMascotSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Hummy waving both arms on a sketched ground line, assembled from the design's
/// separate vector layers at their original sizes and positions.
struct PersonalizationGreetingMascotSubComponent: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            Image(.greetingGround)
                .offset(x: 8.33, y: 65.5)
            Image(.greetingLeftArm)
                .offset(x: 0, y: 8.67)
            Image(.greetingRightArm)
                .offset(x: 110.33, y: 5.67)
            Image(.greetingMascot)
                .offset(x: 43.83, y: 0)
        }
        .frame(width: 148.16, height: 78, alignment: .topLeading)
        .accessibilityHidden(true)
    }
}

#Preview {
    PersonalizationGreetingMascotSubComponent()
        .padding()
        .background(PersonalizationColor.backgroundTop)
}
