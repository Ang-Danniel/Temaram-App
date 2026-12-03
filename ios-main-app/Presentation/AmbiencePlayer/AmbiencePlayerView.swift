//
//  AmbiencePlayerView.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import SwiftUI
import Swinject

/// The main screen once the user is set up: the playing preset shown as a
/// room scene, its playback controls, and Humie at the bottom.
///
/// - The home name opens Room Sync.
/// - Room Control pushes Room Detail.
/// - The alarm clock, and the hint over it, open the schedule.
/// - The timer opens the focus duration picker.
/// - Tapping Humie or swiping up opens the Humie chat.
struct AmbiencePlayerView: View {
    @State private var viewModel: AmbiencePlayerViewModel
    /// Made the first time the chat opens and kept after, so the
    /// conversation and tokens survive closing the sheet.
    @State private var humieChat: HumieChatViewModel?

    /// Pass a view model for previews and tests; otherwise a new one is made.
    init(viewModel: AmbiencePlayerViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? AmbiencePlayerViewModel())
    }

    var body: some View {
        VStack(spacing: 0) {
            AmbiencePlayerHeaderSubComponent(
                homeName: viewModel.homeName,
                onHomeTap: { viewModel.present(.roomSync) },
                onHomeControlTap: viewModel.openHomeControl
            )

            AmbienceSceneSubComponent(
                imageURL: viewModel.preset?.imageURL,
                alarmTime: AmbiencePlayerFormatter.clockTime(
                    hour: viewModel.alarmHour,
                    minute: viewModel.alarmMinute
                ),
                onAlarmTap: viewModel.openSchedule,
                showsAutomationHint: viewModel.showsAutomationHint,
                onCloseAutomationHint: viewModel.dismissAutomationHint
            )
            .padding(.top, 16)

            if let preset = viewModel.preset {
                PresetSummarySubComponent(
                    title: preset.title,
                    subtitle: preset.subtitle
                )
                .padding(.horizontal, 32)
                .padding(.top, 24)

                PresetControlsSubComponent(
                    focusTimer: viewModel.focusTimer,
                    elements: preset.elements,
                    isPlaying: viewModel.isPlaying,
                    onTimerTap: { viewModel.present(.focusTimer) },
                    onPlayTap: viewModel.togglePlayback
                )
                .padding(.top, 18)
            } else {
                AmbiencePlayerEmptySubComponent(isLoading: viewModel.isLoadingPreset)
                    .padding(.top, 22)
            }

            HumieDockSubComponent(action: openHumieChat)
                .padding(.top, 24)
        }
        .ignoresSafeArea(edges: .bottom)
        .background(AmbiencePlayerColor.wall.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .simultaneousGesture(swipeUpToHumie)
        .task {
            await viewModel.loadHomeSyncRooms()
        }
        .sheet(item: $viewModel.activeSheet) { sheet in
            switch sheet {
            case .roomSync:
                HomeSyncSheetSubComponent(
                    rooms: viewModel.homeSyncRooms,
                    syncedRoomIDs: $viewModel.syncedRoomIDs,
                    isLoading: viewModel.isLoadingHomeSyncRooms,
                    failureMessage: viewModel.homeSyncFailureMessage,
                    onRetry: { Task { await viewModel.loadHomeSyncRooms() } }
                )
            case .focusTimer:
                FocusTimerPickerSheetSubComponent(
                    current: viewModel.focusDuration,
                    onApply: viewModel.applyFocusDuration
                )
            case .humieChat:
                if let humieChat {
                    HumieChatView(viewModel: humieChat, onTryPreset: viewModel.tryPreset)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                }
            }
        }
    }

    /// A clear upward swipe anywhere on the screen opens the Humie chat.
    private var swipeUpToHumie: some Gesture {
        DragGesture(minimumDistance: 25)
            .onEnded { value in
                let isSwipeUp = value.translation.height < -60
                let isVertical = abs(value.translation.height) > abs(value.translation.width)
                guard isSwipeUp, isVertical, viewModel.activeSheet == nil else { return }
                openHumieChat()
            }
    }

    private func openHumieChat() {
        if humieChat == nil {
            humieChat = HumieChatViewModel(speech: container.resolve((any SpeechTranscribing).self)!)
        }
        viewModel.present(.humieChat)
    }
}

#if DEBUG
#Preview("Playing") {
    NavigationStack {
        AmbiencePlayerView(viewModel: AmbiencePlayerViewModel(preset: PresetPreviewData.presets[0]))
    }
}

#Preview("Empty") {
    NavigationStack {
        AmbiencePlayerView(viewModel: AmbiencePlayerViewModel(isLoadingPreset: false))
            .environment(\.ambienceWindowTap, {})
    }
}
#endif
