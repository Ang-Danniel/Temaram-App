enum UserOnBoardingPersonalizationState: Equatable {
    case needsPersonalization
    case finishPersonalization
}

enum UserOnBoardingPairingDeviceState: Equatable {
    case noDevicePairedYet
    case oneDeviceAlreadyPaired
}
