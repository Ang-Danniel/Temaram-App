//
//  RoomControlView.swift
//  ios-main-app
//
//  Created by Danniel on 20/11/26.
//

import SwiftUI
import Swinject

/// Room Control: the devices in each room, grouped into the Temaram device
/// and other devices, with a switch for the whole room at the bottom.
///
/// Rooms and devices load from the server when the screen appears and on
/// pull to refresh.
struct RoomControlView: View {

    @State private var logic: RoomControlViewModel

    /// Builds the view model from the use cases registered in `container`.
    init(container: Container = container) {
        _logic = State(initialValue: RoomControlViewModel(
            listRoomsUseCase: container.resolve(GetOrCreateRoomsUseCase.self)!,
            listDevicesUseCase: container.resolve(ListDevicesUseCase.self)!,
            createRoomUseCase: container.resolve(CreateRoomUseCase.self)!
        ))
    }

    /// Uses `viewModel` as is, e.g. one backed by preview data.
    init(viewModel: RoomControlViewModel) {
        _logic = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                RoomControlRoomTabsSubComponent(rooms: logic.rooms, selection: $logic.selectedRoom)

                if logic.isLoadingFirstTime {
                    ProgressView()
                        .tint(RoomControlColor.textDefault)
                        .frame(maxWidth: .infinity, minHeight: 200)
                } else if let message = logic.failureMessage {
                    failureCard(message)
                } else {
                    deviceSections
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 32)
        }
        // Always bounces, even when everything fits, so pull to refresh works.
        .scrollIndicators(.hidden)
        .refreshable {
            await logic.load()
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            RoomControlRoomSwitchBarSubComponent(isOn: $logic.isRoomOn)
        }
        .background {
            RoomControlGlowBackgroundSubComponent(color: RoomControlColor.warmBeam)
                .opacity(logic.isRoomOn ? 1 : 0.3)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(RoomControlColor.canvasGradient)
                .ignoresSafeArea()
        }
        .sheet(item: $logic.presentedLight) { device in
            LightControlView(device: device)
        }
        .navigationTitle("Room Control")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("New Room", systemImage: "plus") {
                    logic.startNewRoom()
                }
                .disabled(logic.isCreatingRoom)
            }
        }
        .alert("New Room", isPresented: $logic.isNamingNewRoom) {
            TextField("Room name", text: $logic.newRoomName)
                .textInputAutocapitalization(.words)
            Button("Cancel", role: .cancel) {}
            // No `.disabled` for a blank name: alert buttons don't update while
            // typing, so it would stay greyed out. `createRoom()` ignores a blank name.
            Button("Create") {
                Task { await logic.createRoom() }
            }
        } message: {
            Text("Give the room a name, like Bedroom or Living Room.")
        }
        .alert(
            "Couldn't Create Room",
            isPresented: Binding(
                get: { logic.createRoomErrorMessage != nil },
                set: { if !$0 { logic.createRoomErrorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(logic.createRoomErrorMessage ?? "")
        }
        .preferredColorScheme(.dark)
        .task {
            await logic.load()
        }
    }

    @ViewBuilder
    private var deviceSections: some View {
        RoomControlDeviceSectionSubComponent(
            title: "Temaram Device",
            devices: logic.temaramDevices,
            onDeviceToggle: { logic.toggleDevice($0) },
            onDeviceTap: { logic.openDevice($0) },
            onAddDevice: { logic.addDevice() }
        )

        RoomControlDeviceSectionSubComponent(
            title: "Other Devices",
            groupTitle: "Light Device",
            devices: logic.lightDevices,
            onDeviceToggle: { logic.toggleDevice($0) },
            onDeviceTap: { logic.openDevice($0) },
            onAddDevice: { logic.addDevice() }
        )
    }

    private func failureCard(_ message: String) -> some View {
        VStack(spacing: 12) {
            Text("Couldn't Load Devices")
                .font(.roomControlCardTitle)
                .foregroundStyle(RoomControlColor.textDefault)
            Text(message)
                .font(.roomControlCardDetail)
                .foregroundStyle(RoomControlColor.textSubtle)
                .multilineTextAlignment(.center)
            Button("Retry") {
                Task { await logic.load() }
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(RoomControlColor.surfaceInset, in: .rect(cornerRadius: 32))
        .overlay {
            RoundedRectangle(cornerRadius: 32)
                .strokeBorder(RoomControlColor.borderDefault)
        }
    }
}

#if DEBUG
#Preview("Room Control") {
    NavigationStack {
        RoomControlView(viewModel: RoomPreviewData.roomControlViewModel())
    }
}

#Preview("Room Control, nothing paired, no rooms") {
    NavigationStack {
        RoomControlView(viewModel: RoomPreviewData.roomControlViewModel(rooms: [], devices: []))
    }
}

#Preview("Room Control, load fails") {
    NavigationStack {
        RoomControlView(viewModel: RoomPreviewData.roomControlViewModel(fails: true))
    }
}
#endif
