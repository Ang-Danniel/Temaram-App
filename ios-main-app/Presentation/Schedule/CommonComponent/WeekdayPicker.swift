//
//  WeekdayPicker.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// A row of weekday circles; each tap adds or removes that day.
struct WeekdayPicker: View {
    /// Calendar weekday numbers, where 1 is Sunday.
    @Binding var selection: Set<Int>

    private let calendar = Calendar.current

    var body: some View {
        HStack(spacing: 0) {
            ForEach(calendar.orderedWeekdays, id: \.self) { weekday in
                WeekdayButton(
                    symbol: calendar.veryShortStandaloneWeekdaySymbols[weekday - 1],
                    name: calendar.standaloneWeekdaySymbols[weekday - 1],
                    isSelected: selection.contains(weekday)
                ) {
                    toggle(weekday)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func toggle(_ weekday: Int) {
        if selection.contains(weekday) {
            selection.remove(weekday)
        } else {
            selection.insert(weekday)
        }
    }
}

extension Calendar {
    /// Weekday numbers (1 is Sunday) starting from the locale's first weekday.
    var orderedWeekdays: [Int] {
        (0 ..< 7).map { (firstWeekday - 1 + $0) % 7 + 1 }
    }
}


#Preview {
    @Previewable @State var selection: Set = [2]

    WeekdayPicker(selection: $selection)
        .padding()
}
