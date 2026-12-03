#if DEBUG
//
//  SchedulePreviewData.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import Foundation

/// Schedules and stand-in use cases for SwiftUI previews. Nothing here
/// touches the network.
///
/// The enabled schedules draw the design's dial: an afternoon arc from noon,
/// an evening one and an overnight one. Saving a name containing "fail"
/// returns an error, so the error alert can be checked.
enum SchedulePreviewData {

    /// Today at `hour`:`minute`.
    static func time(_ hour: Int, _ minute: Int = 0) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now
    }

    static let schedules: [Schedule] = [
        Schedule(
            scheduleId: "preview-afternoon",
            name: "Afternoon Focus",
            startTime: time(12),
            finishTime: time(17, 30),
            repeatPattern: "Everyday"
        ),
        Schedule(
            scheduleId: "preview-honeymoon",
            name: "Honeymoon",
            startTime: time(18, 45),
            finishTime: time(21),
            repeatPattern: "Weekdays"
        ),
        Schedule(
            scheduleId: "preview-sleep",
            name: "Deep Sleep",
            startTime: time(21, 30),
            finishTime: time(6, 30),
            repeatPattern: "Everyday"
        ),
        Schedule(
            scheduleId: "preview-brunch",
            name: "Weekend Brunch",
            startTime: time(10),
            finishTime: time(11),
            repeatPattern: "Weekends",
            isEnabled: false
        ),
        Schedule(
            scheduleId: "preview-reading",
            name: "Reading Hour",
            startTime: time(20),
            finishTime: time(20, 45),
            // Spelled like other clients may save it; the app reads either way.
            repeatPattern: "MON,TUE,WED",
            isEnabled: false
        )
    ]

    /// Which preview preset each schedule plays.
    static let presetIDs: [Schedule.ID: PresetModel.ID] = [
        // Server presets only: Humie's can't be scheduled.
        "preview-afternoon": "preview-desert",
        "preview-honeymoon": "preview-sumba",
        "preview-sleep": "preview-desert",
        "preview-brunch": "preview-sumba",
        "preview-reading": "preview-desert"
    ]

    static var details: [ScheduleDetail] {
        schedules.map { detail(for: $0) }
    }

    static func detail(for schedule: Schedule) -> ScheduleDetail {
        ScheduleDetail(
            id: schedule.id,
            name: schedule.name,
            presetId: presetIDs[schedule.id] ?? "",
            startTime: schedule.startTime,
            finishTime: schedule.finishTime,
            repeatPattern: schedule.repeatPattern,
            createdAt: .now,
            updatedAt: .now
        )
    }

    /// A blank Add Schedule form at 9:41 for 45 minutes, as in the design.
    static func newDetail() -> ScheduleDetail {
        var detail = ScheduleDetail.newSchedule(presetID: PresetPreviewData.presets[1].id, now: time(9, 41))
        detail.finishTime = time(10, 26)
        return detail
    }

    /// A helper backed by an in-memory store. With `failure`, loading the
    /// list fails with that message.
    @MainActor
    static func scheduleHelper(
        schedules: [Schedule]? = nil,
        presets: [PresetModel]? = nil,
        failure: String? = nil
    ) -> ScheduleHelper {
        let store = PreviewScheduleStore(schedules: schedules ?? self.schedules)
        return ScheduleHelper(
            listSchedulesUseCase: PreviewListSchedulesUseCase(store: store, failure: failure),
            createScheduleUseCase: PreviewCreateScheduleUseCase(store: store),
            getScheduleDetailUseCase: PreviewGetScheduleDetailUseCase(store: store),
            updateScheduleUseCase: PreviewUpdateScheduleUseCase(store: store),
            deleteScheduleUseCase: PreviewDeleteScheduleUseCase(store: store),
            listPresetsUseCase: PreviewSchedulePresetsUseCase(presets: presets ?? PresetPreviewData.presets)
        )
    }
}

// MARK: - Stand-in use cases

/// Shared state so creating, editing and deleting show up in the list.
private final class PreviewScheduleStore {
    var schedules: [Schedule]
    var details: [Schedule.ID: ScheduleDetail]

    init(schedules: [Schedule]) {
        self.schedules = schedules
        details = Dictionary(
            uniqueKeysWithValues: schedules.map { ($0.id, SchedulePreviewData.detail(for: $0)) }
        )
    }

    static func refusal<T>(for name: String) -> ProcessResultData<T>? {
        name.localizedCaseInsensitiveContains("fail")
            ? .errorObject(message: "The schedule couldn't be saved. Try again.")
            : nil
    }
}

private struct PreviewListSchedulesUseCase: ListSchedulesUseCase {
    let store: PreviewScheduleStore
    let failure: String?

    func execute() async -> ProcessResultData<[Schedule]> {
        if let failure { return .errorObject(message: failure) }
        return ProcessResultData(message: "", data: store.schedules)
    }
}

private struct PreviewGetScheduleDetailUseCase: GetScheduleDetailUseCase {
    let store: PreviewScheduleStore

    func execute(scheduleId: String) async -> ProcessResultData<ScheduleDetail> {
        guard let detail = store.details[scheduleId] else {
            return .errorObject(message: "This schedule no longer exists.")
        }
        return ProcessResultData(message: "", data: detail)
    }
}

private struct PreviewCreateScheduleUseCase: CreateScheduleUseCase {
    let store: PreviewScheduleStore

    func execute(
        name: String,
        presetId: String,
        startTime: String,
        finishTime: String,
        repeatPattern: String
    ) async -> ProcessResultData<String> {
        if let refusal: ProcessResultData<String> = PreviewScheduleStore.refusal(for: name) { return refusal }
        let id = "preview-\(UUID().uuidString)"
        let schedule = Schedule(
            scheduleId: id,
            name: name,
            startTime: startTime.toDate(),
            finishTime: finishTime.toDate(),
            repeatPattern: repeatPattern
        )
        store.schedules.append(schedule)
        var detail = SchedulePreviewData.detail(for: schedule)
        detail.presetId = presetId
        store.details[id] = detail
        return ProcessResultData(message: "", data: id)
    }
}

private struct PreviewUpdateScheduleUseCase: UpdateScheduleUseCase {
    let store: PreviewScheduleStore

    func execute(scheduleId: String, scheduleData: ScheduleDetail) async -> ProcessResultData<Bool> {
        if let refusal: ProcessResultData<Bool> = PreviewScheduleStore.refusal(for: scheduleData.name) { return refusal }
        guard let index = store.schedules.firstIndex(where: { $0.id == scheduleId }) else {
            return .errorObject(message: "This schedule no longer exists.")
        }
        store.schedules[index].name = scheduleData.name
        store.schedules[index].startTime = scheduleData.startTime
        store.schedules[index].finishTime = scheduleData.finishTime
        store.schedules[index].repeatPattern = scheduleData.repeatPattern
        store.details[scheduleId] = scheduleData
        return ProcessResultData(message: "", data: true)
    }
}

private struct PreviewDeleteScheduleUseCase: DeleteScheduleUseCase {
    let store: PreviewScheduleStore

    func execute(scheduleId: String) async -> ProcessResultData<Bool> {
        store.schedules.removeAll { $0.id == scheduleId }
        store.details[scheduleId] = nil
        return ProcessResultData(message: "", data: true)
    }
}

private struct PreviewSchedulePresetsUseCase: ListPresetsUseCase {
    let presets: [PresetModel]

    func execute() async -> ProcessResultData<[PresetModel]> {
        ProcessResultData(message: "", data: presets)
    }
}
#endif
