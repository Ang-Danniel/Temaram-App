//
//  PairingDeviceStep.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

/// Every page of the pairing flow, in display order.
enum PairingDeviceStep: Int, CaseIterable, Identifiable {
    /// Instructions for putting the device into pairing mode. The first
    /// page: the onboarding greeting already asked to pair a Temaram device.
    case pairingMode
    /// Devices found nearby.
    case discovery
    /// Bluetooth connection in progress.
    case connecting
    /// Wi-Fi credentials for the device.
    case network
    /// Name the device and pick its room.
    case ready

    var id: Int { rawValue }

    /// What the header shows above the page body.
    var headerStyle: PairingDeviceHeaderStyle {
        switch self {
        case .pairingMode, .discovery, .network, .ready:
            .progress
        case .connecting:
            .hidden
        }
    }

    /// Whether the "Next" button sits at the bottom of the page.
    var showsNextButton: Bool {
        switch self {
        case .pairingMode, .discovery, .network, .ready:
            true
        case .connecting:
            false
        }
    }

    /// The steps that the progress indicator counts.
    static let progressSteps: [PairingDeviceStep] = [.pairingMode, .discovery, .network, .ready]

    /// Position inside `progressSteps`, or `nil` for pages outside it.
    var progressIndex: Int? {
        Self.progressSteps.firstIndex(of: self)
    }
}
