//
//  ScheduleCardSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import SwiftUI

/// A scheduled ritual: its name, time and preset, with an on/off switch.
///
/// Tapping anywhere but the switch calls `onSelect`.
struct ScheduleCardSubComponent: View {
    /// Which lines the card shows, following the design.
    enum Style {
        /// All Schedule: "18:00 → 22:00" over "Preset • Every Sunday".
        case list
        /// Daily Rituals: "18:00 → Everyday" over "Preset • 45 min".
        case upcoming
    }

    @Binding var schedule: Schedule
    var presetName: String?
    var style: Style = .list
    var onSelect: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// One line each, as designed; more at accessibility sizes, where one
    /// line only fits a word or two.
    private var lineLimit: Int {
        dynamicTypeSize.isAccessibilitySize ? 3 : 1
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(schedule.name)
                        .font(.scheduleCardName)
                        .foregroundStyle(ScheduleColor.textDefault)
                        .lineLimit(lineLimit)

                    Text(timeLine)
                        .font(.scheduleCardTime)
                        .foregroundStyle(ScheduleColor.textDefault)
                        .lineLimit(lineLimit)
                        .minimumScaleFactor(0.7)

                    Text(caption)
                        .font(.scheduleCaption)
                        .foregroundStyle(ScheduleColor.textSubtle)
                        .lineLimit(lineLimit)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.scaledSystem(size: 11, relativeTo: .caption2))
                    .foregroundStyle(ScheduleColor.textSubtle)
                    .frame(width: 64, height: 76, alignment: .bottomTrailing)
                    .accessibilityHidden(true)
            }
            .padding(16)
            .frame(minHeight: 122)
            .scheduleCard()
            .contentShape(.rect(cornerRadius: 24))
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            Toggle(schedule.name, isOn: $schedule.isEnabled.playingHaptic { HapticManager.shared.impact(.light) })
                .labelsHidden()
                .tint(.green)
                .padding(.top, 23)
                .padding(.trailing, 17)
        }
        .accessibilityElement(children: .contain)
    }

    private var timeLine: String {
        let start = ScheduleFormatter.time(schedule.startTime)
        switch style {
        case .list:
            return "\(start) → \(ScheduleFormatter.time(schedule.finishTime))"
        case .upcoming:
            return "\(start) → \(ScheduleFormatter.displayRepeatSummary(weekdays: schedule.repeatPattern))"
        }
    }

    private var caption: String {
        let detail = switch style {
        case .list:
            ScheduleFormatter.displayRepeatSummary(weekdays: schedule.repeatPattern)
        case .upcoming:
            ScheduleFormatter.shortDuration(
                .seconds(ScheduleFormatter.calculateDuration(from: schedule.startTime, to: schedule.finishTime))
            )
        }
        guard let presetName, !presetName.isEmpty else { return detail }
        return "\(presetName) • \(detail)"
    }
}

#if DEBUG
#Preview("List and upcoming") {
    @Previewable @State var schedule = SchedulePreviewData.schedules[0]

    VStack(spacing: 12) {
        ScheduleCardSubComponent(schedule: $schedule, presetName: "Sunset in Sumba", style: .list) {}
        ScheduleCardSubComponent(schedule: $schedule, presetName: "Sunset in Sumba", style: .upcoming) {}
        ScheduleCardSubComponent(schedule: $schedule, presetName: nil, style: .list) {}
    }
    .padding(16)
    .frame(maxHeight: .infinity)
    .scheduleScreen()
}
#endif
