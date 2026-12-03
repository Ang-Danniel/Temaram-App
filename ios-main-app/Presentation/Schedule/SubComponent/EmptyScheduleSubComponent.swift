//
//  EmptyScheduleSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import SwiftUI

/// Shown in place of schedule cards when there are none yet.
struct EmptyScheduleSubComponent: View {
    var onAddSchedule: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("No Active Schedule")
                    .font(.scheduleRowLabel)
                    .foregroundStyle(ScheduleColor.textDefault)

                Text("Set an automatic ambience for your daily rest.")
                    .font(.scheduleCaption)
                    .foregroundStyle(ScheduleColor.textSubtle)
            }

            Spacer(minLength: 0)

            Button("Set Schedule", systemImage: "plus", action: onAddSchedule)
                .font(.scheduleCardName)
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .tint(ScheduleColor.accent)
                .foregroundStyle(PresetLibraryColor.textInverse)
        }
        .padding(16)
        .frame(minHeight: 122)
        .scheduleCard()
    }
}

#Preview {
    EmptyScheduleSubComponent {}
        .padding(16)
        .frame(maxHeight: .infinity)
        .scheduleScreen()
}
