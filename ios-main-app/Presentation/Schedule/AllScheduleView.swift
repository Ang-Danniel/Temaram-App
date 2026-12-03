//
//  AllScheduleView.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import SwiftUI

/// Every schedule as a card, newest data on pull to refresh. Tapping a card
/// opens Edit Schedule; + opens Add Schedule.
struct AllScheduleView: View {
    @Bindable var helper: ScheduleHelper

    @State private var isAdding = false
    @State private var editing: ScheduleDetail?
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                header

                LazyVStack(spacing: 12) {
                    if helper.schedules.isEmpty {
                        EmptyScheduleSubComponent { isAdding = true }
                    } else {
                        ForEach($helper.schedules) { $schedule in
                            ScheduleCardSubComponent(
                                schedule: $schedule,
                                presetName: helper.presetName(for: schedule),
                                style: .list
                            ) {
                                openEditor(schedule.id)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
            .animation(.snappy, value: helper.schedules)
        }
        .refreshable {
            // Its own task: SwiftUI cancels a `refreshable` task when the
            // list changes mid-pull, which would cancel the preset lookups.
            let helper = helper
            await Task { await helper.fetchSchedules() }.value
        }
        .navigationTitle("All Schedule")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .scheduleScreen()
        .scheduleEditorDestinations(
            helper: helper,
            isAdding: $isAdding,
            editing: $editing
        )
        .scheduleErrorAlert($errorMessage)
    }

    private var header: some View {
        HStack {
            Text("All Schedule")
                .font(.scheduleTitle)
                .foregroundStyle(ScheduleColor.textDefault)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            Button("Add Schedule", systemImage: "plus") {
                isAdding = true
            }
            .labelStyle(.iconOnly)
            .font(.title3)
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .controlSize(.large)
        }
    }

    private func openEditor(_ id: Schedule.ID) {
        Task {
            if let detail = await helper.detailForEditing(id) {
                editing = detail
            } else {
                errorMessage = helper.detailMessage
            }
        }
    }
}

#if DEBUG
#Preview("All Schedule") {
    let helper = SchedulePreviewData.scheduleHelper()
    NavigationStack {
        AllScheduleView(helper: helper)
            .task {
                await helper.fetchPresets()
                await helper.fetchSchedules()
            }
    }
}

#Preview("All Schedule, none yet") {
    let helper = SchedulePreviewData.scheduleHelper(schedules: [])
    NavigationStack {
        AllScheduleView(helper: helper)
            .task { await helper.fetchSchedules() }
    }
}
#endif
