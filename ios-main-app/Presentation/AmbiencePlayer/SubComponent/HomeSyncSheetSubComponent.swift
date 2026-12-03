//
//  HomeSyncSheetSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import SwiftUI

struct HomeSyncSheetSubComponent: View {

    let rooms: [HomeSyncRoom]
    @Binding var syncedRoomIDs: Set<HomeSyncRoom.ID>
    /// Rooms are loading and there are none to show yet.
    var isLoading = false
    /// Why rooms didn't load, while there are none to show.
    var failureMessage: String?
    var onRetry: () -> Void = {}

    /// Picks stay local while the sheet is open and are only written back
    /// when the checkmark is tapped; swiping the sheet away discards them.
    @State private var draft: HomeSyncSelection
    @Environment(\.dismiss) private var dismiss

    init(
        rooms: [HomeSyncRoom],
        syncedRoomIDs: Binding<Set<HomeSyncRoom.ID>>,
        isLoading: Bool = false,
        failureMessage: String? = nil,
        onRetry: @escaping () -> Void = {}
    ) {
        self.rooms = rooms
        _syncedRoomIDs = syncedRoomIDs
        self.isLoading = isLoading
        self.failureMessage = failureMessage
        self.onRetry = onRetry
        _draft = State(initialValue: HomeSyncSelection(
            roomIDs: rooms.map(\.id),
            selectedRoomIDs: syncedRoomIDs.wrappedValue
        ))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    if isLoading {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity, minHeight: 160)
                    } else if let failureMessage {
                        failureCard(failureMessage)
                    } else {
                        ForEach(rooms) { room in
                            HomeSyncRoomRowSubComponent(
                                room: room,
                                isSelected: draft.isSelected(room.id),
                                onTap: {
                                    draft.toggle(room.id)
                                    HapticManager.shared.selection()
                                }
                            )
                        }

                        allRoomsRow
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .animation(.snappy, value: draft)
            }
            .scrollIndicators(.hidden)
            .onChange(of: rooms.map(\.id)) { _, roomIDs in
                // Rooms arrived or changed while the sheet is open: keep the
                // picks that still exist, or take the synced rooms if there
                // were none yet.
                let picks = draft.selectedRoomIDs.isEmpty ? syncedRoomIDs : draft.selectedRoomIDs
                draft = HomeSyncSelection(roomIDs: roomIDs, selectedRoomIDs: picks)
            }
            .navigationTitle("Room sync")
            .navigationSubtitle("choose where your presets will be active")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // A plain glass button, as in the design: the confirmation
                // placement would fill it with the accent color.
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", systemImage: "checkmark", action: confirm)
                }
            }
        }
        .presentationDetents([ .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(44)
        .presentationBackground(AmbiencePlayerColor.homeSyncSheet)
        .preferredColorScheme(.dark)
    }

    private var allRoomsRow: some View {
        Toggle(isOn: $draft.isAllRoomsSelected.playingHaptic { HapticManager.shared.impact(.light) }) {
            VStack(alignment: .leading, spacing: 4) {
                Text("All Room")
                    .font(.headline)
                    .foregroundStyle(.white)

                Text("Sync Preset to All active room")
                    .font(.footnote)
                    .foregroundStyle(.white)
            }
        }
        .tint(AmbiencePlayerColor.lavender)
        .padding(16)
        .frame(minHeight: 82)
        .homeSyncCardStyle()
    }

    private func failureCard(_ message: String) -> some View {
        VStack(spacing: 12) {
            Text("Couldn't Load Rooms")
                .font(.headline)
                .foregroundStyle(.white)
            Text(message)
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
            Button("Retry", action: onRetry)
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .homeSyncCardStyle()
    }

    private func confirm() {
        syncedRoomIDs = draft.selectedRoomIDs
        dismiss()
    }
}

#Preview {
    @Previewable @State var syncedRoomIDs: Set<HomeSyncRoom.ID> = []
    let rooms = [
        HomeSyncRoom(id: "preview-bedroom", name: "Jatayu Bedroom", iconName: "bed.double.fill", lightDeviceCount: 4, audioDeviceCount: 2),
        HomeSyncRoom(id: "preview-toilet", name: "Toilet", iconName: "toilet.fill", lightDeviceCount: 2, audioDeviceCount: 0)
    ]

    Color.black
        .sheet(isPresented: .constant(true)) {
            HomeSyncSheetSubComponent(rooms: rooms, syncedRoomIDs: $syncedRoomIDs)
        }
}

#if DEBUG
#Preview("From rooms and devices") {
    @Previewable @State var syncedRoomIDs: Set<HomeSyncRoom.ID> = ["7cd26a5b682d"]
    let rooms = RoomPreviewData.rooms.map { HomeSyncRoom(room: $0, devices: RoomPreviewData.devices) }

    Color.black
        .sheet(isPresented: .constant(true)) {
            HomeSyncSheetSubComponent(rooms: rooms, syncedRoomIDs: $syncedRoomIDs)
        }
}

#Preview("Loading") {
    @Previewable @State var syncedRoomIDs: Set<HomeSyncRoom.ID> = []

    Color.black
        .sheet(isPresented: .constant(true)) {
            HomeSyncSheetSubComponent(rooms: [], syncedRoomIDs: $syncedRoomIDs, isLoading: true)
        }
}

#Preview("Load fails") {
    @Previewable @State var syncedRoomIDs: Set<HomeSyncRoom.ID> = []

    Color.black
        .sheet(isPresented: .constant(true)) {
            HomeSyncSheetSubComponent(
                rooms: [],
                syncedRoomIDs: $syncedRoomIDs,
                failureMessage: "Couldn't load your rooms. Check your connection and try again."
            )
        }
}
#endif
