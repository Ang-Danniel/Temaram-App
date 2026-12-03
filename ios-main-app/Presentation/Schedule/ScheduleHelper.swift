//
//  ScheduleHelper.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import Foundation
import SwiftUI

/// A centralized state helper and view model responsible for managing automation routines,
/// delegating CRUD operations to domain use cases, exposing active presets dynamically, and tracking granular screen states.
///
/// Designed specifically for Swift's modern `@Observable` macro (iOS 17+), allowing seamless
/// two-way bindings via `@Bindable` projections in SwiftUI views.
///
/// ## Usage:
/// ```swift
/// struct ScheduleView: View {
///     @State var helper = ScheduleHelper(
///         listSchedulesUseCase: ...,
///         createScheduleUseCase: ...,
///         getScheduleDetailUseCase: ...,
///         updateScheduleUseCase: ...,
///         deleteScheduleUseCase: ...,
///         listPresetsUseCase: ...
///     )
///
///     var body: some View {
///         List($helper.schedules) {$schedule in
///             Toggle(schedule.name, isOn: $schedule.isEnabled)
///         }
///         .task {
///             await helper.fetchSchedules()
///             await helper.fetchPresets()
///         }
///     }
/// }
/// ```
@MainActor
@Observable
class ScheduleHelper {
    
    // MARK: - Active Data Entities
    
    /// The live array of active automation schedules.
    ///
    /// Public setter is enabled to allow `@Bindable` array element projections ($helper.schedules) in SwiftUI views.
    var schedules: [Schedule] = []
    
    /// The comprehensive detail entity of a selected routine retrieved from the backend API.
    var selectedScheduleDetail: ScheduleDetail? = nil
    
    /// The list of available preset domain entities fetched dynamically from the backend.
    var presets: [PresetModel] = []
    
    /// Convenience computed property returning available preset names for UI pickers.
    var presetNames: [String] {
        presets.map { $0.title }
    }
    
    // MARK: - Granular CRUD States & Messages
    
    // 1. Fetch List State
    /// Operational state for loading the schedule list.
    var schedulesState: ScreenState<Void> = .idle
    /// Error message when fetching the schedule list fails.
    var schedulesMessage: String? = nil
    
    // 2. Fetch Detail State
    /// Operational state for fetching a single schedule detail.
    var detailState: ScreenState<Void> = .idle
    /// Error message when fetching a schedule detail fails.
    var detailMessage: String? = nil
    
    // 3. Fetch Presets State
    /// Operational state for fetching available diffuser presets.
    var presetsState: ScreenState<Void> = .idle
    /// Message or error description produced when fetching presets.
    var presetsMessage: String? = nil
    
    // 4. Create State
    /// Operational state for schedule creation requests.
    var createScheduleState: ScreenState<Void> = .idle
    /// Error message when schedule creation fails.
    var createScheduleMessage: String? = nil
    
    // 5. Update State
    /// Operational state for schedule modification requests.
    var updateScheduleState: ScreenState<Void> = .idle
    /// Error message when schedule update fails.
    var updateScheduleMessage: String? = nil
    
    // 6. Delete State
    /// Operational state for schedule deletion requests.
    var deleteScheduleState: ScreenState<Void> = .idle
    /// Error message when schedule deletion fails.
    var deleteScheduleMessage: String? = nil
    
    // MARK: - Domain Dependencies (Use Cases)
    
    private let listSchedulesUseCase: ListSchedulesUseCase
    private let createScheduleUseCase: CreateScheduleUseCase
    private let getScheduleDetailUseCase: GetScheduleDetailUseCase
    private let updateScheduleUseCase: UpdateScheduleUseCase
    private let deleteScheduleUseCase: DeleteScheduleUseCase
    private let listPresetsUseCase: ListPresetsUseCase
    
    /// Each schedule's preset ID, by schedule ID. The list endpoint doesn't
    /// return presets, so these come from each schedule's detail after the
    /// list loads; a schedule whose detail failed has no entry.
    var presetIDs: [Schedule.ID: String] = [:]

    // MARK: - Computed Properties

    /// The index of the enabled schedule that is running now or starts next,
    /// taking its repeat days into account.
    var upcomingIndex: Int? {
        upcomingIndex(after: .now)
    }

    /// The ID of the schedule at `upcomingIndex`.
    var upcomingID: Schedule.ID? {
        upcomingIndex.map { schedules[$0].id }
    }

    /// The index of the enabled schedule that is running at `date` or starts
    /// soonest after it.
    func upcomingIndex(after date: Date) -> Int? {
        schedules.indices
            .filter { schedules[$0].isEnabled }
            .compactMap { index in
                Self.nextEnd(of: schedules[index], after: date).map { (index, $0) }
            }
            .min { $0.1 < $1.1 }?
            .0
    }

    /// When the next run of `schedule` that hasn't finished by `date` ends.
    /// Ordering by end time puts a running schedule first, then the next to
    /// start. A schedule that doesn't repeat counts on any day.
    private static func nextEnd(of schedule: Schedule, after date: Date) -> Date? {
        let calendar = Calendar.current
        let days = ScheduleFormatter.weekdays(from: schedule.repeatPattern)
        let duration = ScheduleFormatter.calculateDuration(from: schedule.startTime, to: schedule.finishTime)
        let time = calendar.dateComponents([.hour, .minute], from: schedule.startTime)
        let startOfToday = calendar.startOfDay(for: date)

        // Yesterday too, for a run that started before midnight and is still going.
        for offset in -1 ... 7 {
            guard
                let day = calendar.date(byAdding: .day, value: offset, to: startOfToday),
                let start = calendar.date(
                    bySettingHour: time.hour ?? 0,
                    minute: time.minute ?? 0,
                    second: 0,
                    of: day
                )
            else { continue }
            let end = start.addingTimeInterval(duration)
            let isOnDay = days.isEmpty || days.contains(calendar.component(.weekday, from: start))
            if isOnDay, end > date {
                return end
            }
        }
        return nil
    }

    /// The name of the preset `schedule` plays, once its detail has loaded.
    func presetName(for schedule: Schedule) -> String? {
        guard let id = presetIDs[schedule.id] else { return nil }
        return presets.first { $0.id == id }?.title
    }
    
    // MARK: - Initialization
    
    /// Initializes `ScheduleHelper` with domain logic dependencies for endpoint interaction.
    ///
    /// - Parameters:
    ///   - listSchedulesUseCase: Domain use case for retrieving schedules.
    ///   - createScheduleUseCase: Domain use case for creating schedules.
    ///   - getScheduleDetailUseCase: Domain use case for retrieving single schedule details.
    ///   - updateScheduleUseCase: Domain use case for updating schedule configurations.
    ///   - deleteScheduleUseCase: Domain use case for removing schedules.
    ///   - listPresetsUseCase: Domain use case for retrieving available presets.
    init(
        listSchedulesUseCase: ListSchedulesUseCase,
        createScheduleUseCase: CreateScheduleUseCase,
        getScheduleDetailUseCase: GetScheduleDetailUseCase,
        updateScheduleUseCase: UpdateScheduleUseCase,
        deleteScheduleUseCase: DeleteScheduleUseCase,
        listPresetsUseCase: ListPresetsUseCase
    ) {
        self.listSchedulesUseCase = listSchedulesUseCase
        self.createScheduleUseCase = createScheduleUseCase
        self.getScheduleDetailUseCase = getScheduleDetailUseCase
        self.updateScheduleUseCase = updateScheduleUseCase
        self.deleteScheduleUseCase = deleteScheduleUseCase
        self.listPresetsUseCase = listPresetsUseCase
    }
    
    // MARK: - Helper Methods
    
    /// Resolves the actual preset ID string corresponding to a target preset name.
    ///
    /// - Parameter name: The name of the preset to search.
    /// - Returns: The matching preset ID string, or `name` if no match is found.
    func presetId(forName name: String) -> String {
        presets.first(where: { $0.title == name })?.id ?? name
    }
    
    // MARK: - Data Fetching
    
    /// Asynchronously retrieves the latest list of user schedules from the backend API.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the Routines dashboard view appears (e.g., via `.task` or `.onAppear`), or automatically
    /// called to refresh the UI state after a successful mutation (create/delete).
    ///
    /// **Usage Example:**
    /// ```swift
    /// .task {
    ///     await helper.fetchSchedules()
    /// }
    /// ```
    func fetchSchedules() async {
        self.schedulesState = .loading
        self.schedulesMessage = nil
        
        let result = await listSchedulesUseCase.execute()
        
        if result.success, let fetchedSchedules = result.data {
            // The switch is kept on this device only (the API has no field
            // for it), so carry it over the reload.
            let switchedOff = Set(schedules.filter { !$0.isEnabled }.map(\.id))
            self.schedules = fetchedSchedules.map { schedule in
                var schedule = schedule
                if switchedOff.contains(schedule.id) { schedule.isEnabled = false }
                return schedule
            }
            self.schedulesState = .success
            await fetchPresetIDs()
        } else {
            self.schedulesMessage = result.message
            self.schedulesState = .failure(message: result.message)
        }
    }
    
    /// Loads every schedule's detail at once to learn its preset, since the
    /// list endpoint doesn't include it. Failures are skipped: that card just
    /// shows no preset name.
    func fetchPresetIDs() async {
        let ids = schedules.map(\.id)
        let useCase = getScheduleDetailUseCase
        let found = await withTaskGroup(of: (Schedule.ID, String?).self) { group in
            for id in ids {
                group.addTask { @MainActor in
                    let result = await useCase.execute(scheduleId: id)
                    return (id, result.success ? result.data?.presetId : nil)
                }
            }
            var found: [Schedule.ID: String] = [:]
            for await (id, presetID) in group {
                if let presetID, !presetID.isEmpty { found[id] = presetID }
            }
            return found
        }
        // A failed lookup keeps the preset it had, so a flaky request
        // doesn't blank the card.
        var merged = found
        for id in ids where merged[id] == nil {
            merged[id] = presetIDs[id]
        }
        presetIDs = merged
    }

    /// Asynchronously retrieves the comprehensive properties of a specific schedule from the endpoint.
    ///
    /// **When it happens & Use Case:**
    /// Triggered when the user taps on a schedule row to view its details or open the edit form.
    /// Updates the `selectedScheduleDetail` property.
    ///
    /// **Usage Example:**
    /// ```swift
    /// Task {
    ///     await helper.fetchScheduleDetail(scheduleId: "4215c7e9")
    /// }
    /// ```
    ///
    /// - Parameter scheduleId: The unique identifier of the target schedule to inspect.
    func fetchScheduleDetail(scheduleId: String) async {
        self.detailState = .loading
        self.detailMessage = nil
        self.selectedScheduleDetail = nil
        
        let result = await getScheduleDetailUseCase.execute(scheduleId: scheduleId)
        
        if result.success, let detail = result.data {
            self.selectedScheduleDetail = detail
            self.detailState = .success
        } else {
            self.detailMessage = result.message
            self.detailState = .failure(message: result.message)
        }
    }
    
    /// Asynchronously retrieves the list of available presets for schedule selection.
    ///
    /// **When it happens & Use Case:**
    /// Triggered on schedule dashboard load or when opening the Add/Edit schedule forms to populate preset selection pickers.
    ///
    /// **Usage Example:**
    /// ```swift
    /// .task {
    ///     await helper.fetchPresets()
    /// }
    /// ```
    func fetchPresets() async {
        self.presetsState = .loading
        self.presetsMessage = ""
        
        let result = await listPresetsUseCase.execute()
        self.presetsMessage = result.message
        
        if result.success, let fetchedPresets = result.data {
            // Only presets on the server (the user's and the community's): a
            // schedule's presetId must exist there. Humie's built-in ones are
            // app-only, and the server rejects them with a 500.
            self.presets = fetchedPresets.filter { $0.origin != .humie }
            self.presetsState = .success
        } else {
            self.presetsState = .failure(message: result.message)
        }
    }
    
    // MARK: - Schedule Mutations (CRUD)
    
    /// Asynchronously creates a new schedule via `CreateScheduleUseCase`.
    ///
    /// Resolves the raw preset ID automatically if a preset name was stored in `detail.presetId`.
    ///
    /// - Parameter detail: The `ScheduleDetail` entity to create.
    ///
    /// ## Usage:
    /// ```swift
    /// Task {
    ///     await helper.createSchedule(newDetail)
    /// }
    /// ```
    func createSchedule(_ detail: ScheduleDetail) async {
        self.createScheduleState = .loading
        self.createScheduleMessage = nil
        
        let targetPresetId = presetId(forName: detail.presetId)
        
        let result = await createScheduleUseCase.execute(
            name: detail.name,
            presetId: targetPresetId,
            // Always 24-hour "HH:mm", as update sends; the display format
            // would give "6:45 PM" on 12-hour devices.
            startTime: detail.startTime.toHHmm,
            finishTime: detail.finishTime.toHHmm,
            repeatPattern: detail.repeatPattern
        )
        
        if result.success {
            self.createScheduleState = .success
            HapticManager.shared.notify(.success)
            await fetchSchedules()
        } else {
            self.createScheduleMessage = result.message
            self.createScheduleState = .failure(message: result.message)
            HapticManager.shared.notify(.error)
        }
    }
    
    /// Asynchronously updates an existing schedule via `UpdateScheduleUseCase`.
    ///
    /// - Parameter detail: The modified `ScheduleDetail` entity to save.
    ///
    /// ## Usage:
    /// ```swift
    /// Task {
    ///     await helper.updateSchedule(updatedDetail)
    /// }
    /// ```
    func updateSchedule(_ detail: ScheduleDetail) async {
        self.updateScheduleState = .loading
        self.updateScheduleMessage = nil
        
        var targetDetail = detail
        targetDetail.presetId = presetId(forName: detail.presetId)
        
        let result = await updateScheduleUseCase.execute(
            scheduleId: detail.id,
            scheduleData: targetDetail
        )
        
        if result.success {
            self.updateScheduleState = .success
            HapticManager.shared.notify(.success)
            await fetchSchedules()
        } else {
            self.updateScheduleMessage = result.message
            self.updateScheduleState = .failure(message: result.message)
            HapticManager.shared.notify(.error)
        }
    }
    
    /// Asynchronously removes an existing schedule by ID via `DeleteScheduleUseCase`.
    ///
    /// - Parameter scheduleId: The unique identifier of the schedule to delete.
    ///
    /// ## Usage:
    /// ```swift
    /// Task {
    ///     await helper.deleteSchedule(scheduleId: "4215c7e9")
    /// }
    /// ```
    func deleteSchedule(scheduleId: String) async {
        self.deleteScheduleState = .loading
        self.deleteScheduleMessage = nil
        
        let result = await deleteScheduleUseCase.execute(scheduleId: scheduleId)
        
        if result.success {
            self.deleteScheduleState = .success
            HapticManager.shared.notify(.success)
            await fetchSchedules()
        } else {
            self.deleteScheduleMessage = result.message
            self.deleteScheduleState = .failure(message: result.message)
            HapticManager.shared.notify(.error)
        }
    }
}
