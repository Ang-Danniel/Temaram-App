//
//  AmbiencePlayerViewModel.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import Foundation

/// State for the Ambience Player: the playing preset, playback, the focus
/// timer and which sheet is open.
@Observable
@MainActor
final class AmbiencePlayerViewModel {

    // MARK: - Preset

    /// The preset in the window, its title and its elements pill. `nil`
    /// until one has been played.
    var preset: PresetModel?
    /// The last played preset is still being looked up, so the empty state
    /// doesn't flash before it arrives.
    private(set) var isLoadingPreset: Bool
    var alarmHour: Int
    var alarmMinute: Int

    // MARK: - Playback & Focus Timer

    private(set) var playbackState: PresetPlaybackState = .idle
    private(set) var focusDuration: FocusDuration = .alwaysOn
    private(set) var focusTimer: FocusTimerState = .off

    var isPlaying: Bool { playbackState == .playing }

    // MARK: - Automation Hint

    /// Whether the "click here to create automation" bubble over the alarm
    /// clock shows. Closing it hides it until the app is launched again.
    private(set) var showsAutomationHint = !AmbiencePlayerViewModel.isAutomationHintDismissed

    /// Kept in memory only, so the hint comes back on the next launch.
    private static var isAutomationHintDismissed = false

    // MARK: - Sheets

    var activeSheet: AmbiencePlayerSheet?

    // MARK: - Home Sync

    /// The user's rooms with their device counts, for the Home Sync sheet.
    private(set) var homeSyncRooms: [HomeSyncRoom]
    /// Rooms the preset syncs to. Kept on this screen only: the API can't
    /// save it yet.
    var syncedRoomIDs: Set<HomeSyncRoom.ID>
    private(set) var homeSyncState: ScreenState<Void>

    /// The header label, which opens Home Sync: the synced room's name, or
    /// the first one and how many more, e.g. "Super Room +1".
    var homeName: String {
        let synced = homeSyncRooms.filter { syncedRoomIDs.contains($0.id) }
        guard let first = synced.first else {
            return homeSyncRooms.isEmpty ? "Your Rooms" : "Choose a Room"
        }
        return synced.count == 1 ? first.name : "\(first.name) +\(synced.count - 1)"
    }

    /// Rooms are loading and there are none to show yet.
    var isLoadingHomeSyncRooms: Bool {
        if case .loading = homeSyncState { return homeSyncRooms.isEmpty }
        if case .idle = homeSyncState { return homeSyncRooms.isEmpty }
        return false
    }

    /// Why rooms didn't load, while there are none to show.
    var homeSyncFailureMessage: String? {
        if case .failure(let message) = homeSyncState, homeSyncRooms.isEmpty { return message }
        return nil
    }

    private let roomsUseCase: GetOrCreateRoomsUseCase?
    private let devicesUseCase: ListDevicesUseCase?
    private var hasLoadedHomeSyncRooms = false

    private var tickTask: Task<Void, Never>?

    /// Starts with no preset, waiting for `showLastPlayed(_:)`. Pass a preset
    /// for previews.
    ///
    /// Home Sync rooms load from `roomsUseCase` and `devicesUseCase`. Without
    /// them (previews), the sample rooms are shown.
    init(
        preset: PresetModel? = nil,
        isLoadingPreset: Bool = true,
        roomsUseCase: GetOrCreateRoomsUseCase? = nil,
        devicesUseCase: ListDevicesUseCase? = nil
    ) {
        self.preset = preset
        self.isLoadingPreset = preset == nil && isLoadingPreset
        alarmHour = AmbiencePlayerDummyData.alarmHour
        alarmMinute = AmbiencePlayerDummyData.alarmMinute
        self.roomsUseCase = roomsUseCase
        self.devicesUseCase = devicesUseCase
        let isPreview = roomsUseCase == nil || devicesUseCase == nil
        let rooms = isPreview ? AmbiencePlayerDummyData.homeSyncRooms : []
        homeSyncRooms = rooms
        homeSyncState = isPreview ? .success(data: ()) : .idle
        syncedRoomIDs = Set(rooms.prefix(1).map(\.id))
    }

    isolated deinit {
        tickTask?.cancel()
    }

    // MARK: - Actions

    /// Shows the preset played last time, or the empty state when there's none.
    func showLastPlayed(_ preset: PresetModel?) {
        if self.preset == nil {
            self.preset = preset
        }
        isLoadingPreset = false
    }

    func togglePlayback() {
        guard preset != nil else { return }
        if isPlaying {
            pause()
        } else {
            play()
        }
        HapticManager.shared.impact(.medium)
    }

    /// Sets how long the session runs, closes the picker and starts playing.
    func applyFocusDuration(_ duration: FocusDuration) {
        focusDuration = duration
        if let seconds = duration.seconds {
            focusTimer = .counting(remaining: seconds, total: seconds)
        } else {
            focusTimer = .off
        }
        activeSheet = nil
        HapticManager.shared.notify(.success)

        if isPlaying {
            startTicking()
        } else {
            play()
        }
    }

    func present(_ sheet: AmbiencePlayerSheet) {
        activeSheet = sheet
        if sheet == .roomSync {
            Task { await loadHomeSyncRooms() }
        }
    }

    // MARK: - Home Sync

    /// Loads the user's rooms and devices. A user with no rooms gets "My
    /// First Room". The first load syncs to the first room; later loads keep
    /// the picks that still exist.
    func loadHomeSyncRooms() async {
        guard let roomsUseCase, let devicesUseCase else { return }
        homeSyncState = .loading
        async let roomsResult = roomsUseCase.execute()
        async let devicesResult = devicesUseCase.execute()
        let (roomsResponse, devicesResponse) = await (roomsResult, devicesResult)

        guard roomsResponse.success, let rooms = roomsResponse.data else {
            homeSyncState = .failure(message: "Couldn't load your rooms. Check your connection and try again.")
            return
        }
        // Rooms still show if only the devices fail; their counts read 0.
        let devices = devicesResponse.data ?? []

        homeSyncRooms = rooms.map { HomeSyncRoom(room: $0, devices: devices) }
        let roomIDs = Set(homeSyncRooms.map(\.id))
        if hasLoadedHomeSyncRooms {
            syncedRoomIDs.formIntersection(roomIDs)
        } else {
            syncedRoomIDs = Set(homeSyncRooms.prefix(1).map(\.id))
            hasLoadedHomeSyncRooms = true
        }
        homeSyncState = .success(data: ())
    }

    func openHomeControl() {
        AppRoute.push(.roomControl)
    }

    /// "Try" on one of Humie's cards: closes the chat and plays that preset.
    func tryPreset(_ preset: PresetModel) {
        self.preset = preset
        activeSheet = nil
        play()
        HapticManager.shared.notify(.success)
    }

    /// The alarm clock on the desk opens the schedule.
    func openSchedule() {
        AppRoute.push(.schedule)
    }

    /// Hides the automation hint until the app is launched again.
    func dismissAutomationHint() {
        Self.isAutomationHintDismissed = true
        showsAutomationHint = false
    }

    // MARK: - Playback

    private func play() {
        guard !isPlaying, preset != nil else { return }
        playbackState = .playing
        startTicking()
    }

    private func pause() {
        guard isPlaying else { return }
        playbackState = .paused
        stopTicking()
    }

    // MARK: - Focus Countdown

    /// Ticks once a second while playing with a focus timer set.
    private func startTicking() {
        stopTicking()
        guard isPlaying, focusTimer != .off else { return }

        tickTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, let self else { return }
                self.tick()
            }
        }
    }

    private func stopTicking() {
        tickTask?.cancel()
        tickTask = nil
    }

    private func tick() {
        guard isPlaying, case let .counting(remaining, total) = focusTimer else {
            stopTicking()
            return
        }

        if remaining > 1 {
            focusTimer = .counting(remaining: remaining - 1, total: total)
        } else {
            finishFocusSession()
        }
    }

    /// The session ran out: stop the ambience and go back to "Always on".
    private func finishFocusSession() {
        stopTicking()
        playbackState = .idle
        focusDuration = .alwaysOn
        focusTimer = .off
        HapticManager.shared.notify(.success)
    }
}
