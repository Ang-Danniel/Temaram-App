//
//  DurationWheelPicker.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//


//
//  DurationWheelPicker.swift
//  ios-main-app
//
//  Created by Danniel on 27/10/26.
//

import SwiftUI

/// Hours, minutes and (optionally) seconds wheels for a duration under 24 hours.
struct DurationWheelPicker: View {
    @Binding var duration: Duration
    var includesSeconds: Bool

    @State private var hours: Int
    @State private var minutes: Int
    @State private var seconds: Int

    init(duration: Binding<Duration>, includesSeconds: Bool = true) {
        _duration = duration
        self.includesSeconds = includesSeconds
        let total = Int(duration.wrappedValue.components.seconds)
        _hours = State(initialValue: min(total / 3600, 23))
        _minutes = State(initialValue: total % 3600 / 60)
        _seconds = State(initialValue: total % 60)
    }

    var body: some View {
        HStack(spacing: 0) {
            wheel("Hours", unit: "hours", selection: $hours, range: 0 ..< 24)
            wheel("Minutes", unit: "min", selection: $minutes, range: 0 ..< 60)
            if includesSeconds {
                wheel("Seconds", unit: "sec", selection: $seconds, range: 0 ..< 60)
            }
        }
        .onChange(of: [hours, minutes, seconds]) {
            duration = .seconds(hours * 3600 + minutes * 60 + seconds)
        }
    }

    private func wheel(
        _ title: LocalizedStringKey,
        unit: LocalizedStringKey,
        selection: Binding<Int>,
        range: Range<Int>
    ) -> some View {
        HStack(spacing: 4) {
            Picker(title, selection: selection) {
                ForEach(range, id: \.self) { value in
                    Text(value, format: .number)
                        .tag(value)
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(width: 56)
            .clipped()

            Text(unit)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    @Previewable @State var duration = Duration.seconds(15 * 60)

    DurationWheelPicker(duration: $duration)
}
