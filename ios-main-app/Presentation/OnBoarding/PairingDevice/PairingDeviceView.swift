//
//  PairingDeviceView.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// The device pairing flow. One header and "Next" button stay on screen while the
/// page body underneath is swapped, all driven by `PairingDeviceViewModel`.
struct PairingDeviceView: View {
    @State private var viewModel: PairingDeviceViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Measured, so the space kept for the button follows Dynamic Type.
    @State private var bottomActionHeight: CGFloat = 0

    init(viewModel: PairingDeviceViewModel = PairingDeviceViewModel()) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Clears the keyboard *or* the hidden button, not both stacked.
            // The outer reader shrinks with the keyboard, the inner one reaches
            // under it; their difference is the keyboard height, read in one
            // layout pass so the page moves once, together with the keyboard.
            GeometryReader { avoidingKeyboard in
                GeometryReader { underKeyboard in
                VStack(alignment: .leading, spacing: 8) {
                    if viewModel.headerStyle != .hidden {
                        PairingDeviceHeaderSubComponent(
                            style: viewModel.headerStyle,
                            progressIndex: viewModel.step.progressIndex ?? 0,
                            progressCount: PairingDeviceStep.progressSteps.count,
                            onBack: viewModel.back
                        )
                        .padding(.horizontal, 16)
                        .transition(reduceMotion ? .opacity : AnyTransition(.blurReplace))
                    }

                    page
                        .id(viewModel.step)
                        .transition(reduceMotion ? .opacity : AnyTransition(.blurReplace))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                .padding(.bottom, bottomClearance(
                    keyboardHeight: underKeyboard.size.height - avoidingKeyboard.size.height
                ))
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }

            bottomActionLayer
        }
        .background {
            LinearGradient(
                colors: [PairingDeviceColor.backgroundTop, PairingDeviceColor.backgroundBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
        .environment(\.colorScheme, .dark)
        .task {
            // Loaded up front so the room is ready (and My First Room made)
            // by the time the last page asks for it.
            await viewModel.loadRooms()
        }
    }

    // MARK: - Page Body

    /// The body for the current step. Small switch kept here since it only routes.
    @ViewBuilder
    private var page: some View {
        switch viewModel.step {
        case .pairingMode:
            PairingDeviceModePageSubComponent(instructions: viewModel.instructions)
        case .discovery:
            PairingDeviceDiscoveryPageSubComponent(
                devices: viewModel.discoveredDevices,
                isSelected: viewModel.isSelected,
                onSelect: viewModel.select
            )
        case .connecting:
            PairingDeviceConnectingPageSubComponent(progress: viewModel.connectionProgress)
                .task { await viewModel.connect() }
        case .network:
            PairingDeviceNetworkPageSubComponent(ssid: $viewModel.ssid, password: $viewModel.password)
        case .ready:
            PairingDeviceReadyPageSubComponent(
                deviceName: $viewModel.deviceName,
                rooms: viewModel.rooms,
                selectedRoomID: $viewModel.selectedRoomID,
                roomsFailureMessage: viewModel.roomsFailureMessage,
                onRetryRooms: { Task { await viewModel.loadRooms() } }
            )
        }
    }

    // MARK: - Bottom Action

    /// Space kept below the page: the keyboard while it is up (it covers the
    /// button), otherwise the button.
    private func bottomClearance(keyboardHeight: CGFloat) -> CGFloat {
        let buttonHeight = viewModel.step.showsNextButton ? bottomActionHeight : 0
        return max(keyboardHeight, buttonHeight, 0)
    }

    /// Pins the button to the bottom edge so it stays put behind the keyboard
    /// instead of riding up on top of it. The `Spacer` fills the layer, so
    /// ignoring the keyboard extends the layer down rather than re-centering the button.
    private var bottomActionLayer: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            bottomAction
                .onGeometryChange(for: CGFloat.self) { geometry in
                    geometry.size.height
                } action: { height in
                    bottomActionHeight = height
                }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    /// Keeps its identity across the numbered steps, so it stays put while the page behind it changes.
    @ViewBuilder
    private var bottomAction: some View {
        if viewModel.step.showsNextButton {
            PairingDeviceCapsuleButtonSubComponent(
                title: viewModel.step == .ready ? "Let’s Start" : "Next",
                isEnabled: viewModel.canContinue,
                action: viewModel.next
            )
            .padding(.horizontal, 16)
            .transition(reduceMotion ? .opacity : AnyTransition(.blurReplace))
        }
    }
}

// MARK: - Previews

#Preview("Flow") {
    PairingDeviceView()
}

#Preview("Pairing Mode") {
    PairingDeviceView(viewModel: PairingDeviceViewModel(step: .pairingMode))
}

#Preview("Discovery") {
    PairingDeviceView(viewModel: PairingDeviceViewModel(step: .discovery, selectedDeviceID: "temaram-lamp"))
}

#Preview("Connecting") {
    PairingDeviceView(viewModel: PairingDeviceViewModel(step: .connecting))
}

#Preview("Network") {
    PairingDeviceView(viewModel: PairingDeviceViewModel(step: .network, ssid: "SwiftFun"))
}

#Preview("Ready") {
    PairingDeviceView(viewModel: PairingDeviceViewModel(step: .ready, deviceName: "Buat kamar"))
}

#if DEBUG
#Preview("Ready, new user gets My First Room") {
    PairingDeviceView(viewModel: PairingDeviceViewModel(
        step: .ready,
        deviceName: "Buat kamar",
        roomsUseCase: RoomPreviewData.roomsUseCase([])
    ))
}

#Preview("Ready, rooms fail to load") {
    PairingDeviceView(viewModel: PairingDeviceViewModel(
        step: .ready,
        deviceName: "Buat kamar",
        roomsUseCase: RoomPreviewData.roomsUseCase(fails: true)
    ))
}
#endif
