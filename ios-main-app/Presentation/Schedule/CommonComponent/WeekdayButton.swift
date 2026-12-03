//
//  WeekdayButton.swift
//  ios-main-app
//
//  Created by Danniel on 23/10/26.
//

import SwiftUI

/// A 32 pt day pill in the Repeat card. Selected days fill with the accent.
struct WeekdayButton: View {
    var symbol: String
    var name: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(symbol)
                .font(.scheduleRowValue)
                .foregroundStyle(isSelected ? PresetLibraryColor.textInverse : ScheduleColor.textDefault)
                .minimumScaleFactor(0.5)
                .frame(width: 32, height: 32)
                .background(isSelected ? ScheduleColor.accent : ScheduleColor.surfaceInset, in: .circle)
                .overlay {
                    Circle()
                        .strokeBorder(isSelected ? ScheduleColor.accent : ScheduleColor.border, lineWidth: 1)
                }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityLabel(name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack {
        WeekdayButton(symbol: "M", name: "Monday", isSelected: true) {}
        WeekdayButton(symbol: "T", name: "Tuesday", isSelected: false) {}
    }
    .padding()
    .scheduleScreen()
}
