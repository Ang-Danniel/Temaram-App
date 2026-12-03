//
//  ScheduleView.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import SwiftUI
import Swinject

/// Daily Rituals: a 24-hour dial of the user's schedules under the lamp
/// light, and the schedule that runs next.
///
/// "All Schedule" pushes the full list; + and the cards push Add and Edit
/// Schedule. Every screen shares this view's `ScheduleHelper`.
///
/// ## Usage:
/// ```swift
/// NavigationStack {
///     ScheduleView()
/// }
/// ```
struct ScheduleView: View {
    @State private var helper: ScheduleHelper

    @State private var isShowingAll = false
    @State private var isAdding = false
    @State private var editing: ScheduleDetail?
    @State private var errorMessage: String?

    /// Builds the helper from the use cases registered in `container`.
    init(container: Container = container) {
        _helper = State(initialValue: Self.makeHelper(container: container))
    }

    /// Uses `helper` as is, e.g. one backed by preview data.
    init(helper: ScheduleHelper) {
        _helper = State(initialValue: helper)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScheduleDialSubComponent(
                    schedules: helper.schedules,
                    upcomingID: helper.upcomingID,
                    onScheduleTapped: openEditor
                )
                .frame(maxWidth: .infinity)
                .padding(.top, 32)
                .padding(.horizontal, 21)

                upcoming
                    .padding(.top, 87)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .refreshable {
            await refresh()
        }
        .background(alignment: .top) {
            ScheduleLampGlow()
        }
        .navigationTitle("Daily Rituals")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add Schedule", systemImage: "plus") {
                    isAdding = true
                }
            }
        }
        .scheduleScreen()
        .navigationDestination(isPresented: $isShowingAll) {
            AllScheduleView(helper: helper)
        }
        .scheduleEditorDestinations(helper: helper, isAdding: $isAdding, editing: $editing)
        .scheduleErrorAlert($errorMessage)
        .task {
            await refresh()
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private var upcoming: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                isShowingAll = true
            } label: {
                HStack(spacing: 4) {
                    Text("All Schedule")
                    Image(systemName: "chevron.right")
                        .fontWeight(.bold)
                }
                .font(.scheduleLink)
                .foregroundStyle(ScheduleColor.textDefault)
                .frame(minHeight: 44)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)

            switch helper.schedulesState {
            case .loading where helper.schedules.isEmpty, .idle:
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 122)
                    .scheduleCard()

            case .failure(let message):
                failureCard(message)

            default:
                if let index = helper.upcomingIndex {
                    ScheduleCardSubComponent(
                        schedule: $helper.schedules[index],
                        presetName: helper.presetName(for: helper.schedules[index]),
                        style: .upcoming
                    ) {
                        openEditor(helper.schedules[index].id)
                    }
                } else {
                    EmptyScheduleSubComponent { isAdding = true }
                }
            }
        }
    }

    private func failureCard(_ message: String) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Couldn't Load Schedules")
                    .font(.scheduleRowLabel)
                    .foregroundStyle(ScheduleColor.textDefault)
                Text(message)
                    .font(.scheduleCaption)
                    .foregroundStyle(ScheduleColor.textSubtle)
            }
            Spacer(minLength: 0)
            Button("Retry") {
                Task { await refresh() }
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
        }
        .padding(16)
        .frame(minHeight: 122)
        .scheduleCard()
    }

    // MARK: - Actions

    /// Runs in its own task: SwiftUI cancels a `refreshable` task when the
    /// list changes mid-pull, which would cancel the preset lookups.
    private func refresh() async {
        let helper = helper
        await Task {
            await helper.fetchPresets()
            await helper.fetchSchedules()
        }.value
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

    private static func makeHelper(container: Container) -> ScheduleHelper {
        ScheduleHelper(
            listSchedulesUseCase: container.resolve(ListSchedulesUseCase.self)!,
            createScheduleUseCase: container.resolve(CreateScheduleUseCase.self)!,
            getScheduleDetailUseCase: container.resolve(GetScheduleDetailUseCase.self)!,
            updateScheduleUseCase: container.resolve(UpdateScheduleUseCase.self)!,
            deleteScheduleUseCase: container.resolve(DeleteScheduleUseCase.self)!,
            listPresetsUseCase: container.resolve(ListPresetsUseCase.self)!
        )
    }
}

#if DEBUG
#Preview("Daily Rituals") {
    NavigationStack {
        ScheduleView(helper: SchedulePreviewData.scheduleHelper())
    }
}

#Preview("Daily Rituals, none yet") {
    NavigationStack {
        ScheduleView(helper: SchedulePreviewData.scheduleHelper(schedules: []))
    }
}

#Preview("Daily Rituals, load fails") {
    NavigationStack {
        ScheduleView(helper: SchedulePreviewData.scheduleHelper(failure: "The server didn't respond. Try again in a moment."))
    }
}
#endif
