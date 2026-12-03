//
//  FocusTimerPickerSheetSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI

/// Sheet for choosing how long the focus session runs.
///
/// The wheel choice stays local until Apply is tapped; swiping the sheet
/// away keeps the current duration.
struct FocusTimerPickerSheetSubComponent: View {
    let onApply: (FocusDuration) -> Void

    @State private var selection: FocusDuration
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(current: FocusDuration, onApply: @escaping (FocusDuration) -> Void) {
        self.onApply = onApply
        _selection = State(initialValue: current)
    }

    var body: some View {
        VStack(spacing: 24) {
            Picker("Focus duration", selection: $selection) {
                ForEach(FocusDuration.allCases) { duration in
                    Text(duration.title)
                        .tag(duration)
                }
            }
            .pickerStyle(.wheel)

            Button {
                onApply(selection)
            } label: {
                Text("Apply")
                    .font(.ambienceApply)
                    .foregroundStyle(AmbiencePlayerColor.textOnLight)
                    .padding(.horizontal, 24)
                    .frame(minHeight: 44)
                    .background(.white, in: .capsule)
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 48)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity)
        // The fixed height fits the design; larger text sizes get the full sheet.
        .presentationDetents(dynamicTypeSize.isAccessibilitySize ? [.large] : [.height(403)])
        .presentationCornerRadius(64)
        .presentationBackground(AmbiencePlayerColor.surfaceInset)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    Color.black
        .sheet(isPresented: .constant(true)) {
            FocusTimerPickerSheetSubComponent(current: .fortyFiveMinutes, onApply: { _ in })
        }
}
