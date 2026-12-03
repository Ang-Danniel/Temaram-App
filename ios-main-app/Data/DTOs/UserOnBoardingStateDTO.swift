struct UserOnBoardingPersonalizationDTO: Decodable {
    let userId: String
    let completeOnboarding: Bool
}

enum UserOnBoardingPersonalizationStateDTO {
    case needsPersonalization
    case finishPersonalization
    
    func toEntity() -> UserOnBoardingPersonalizationState {
        switch self {
        case .needsPersonalization:
            return .needsPersonalization
        case .finishPersonalization:
            return .finishPersonalization
        }
    }
}

enum UserOnBoardingPairingDeviceStateDTO {
    case noDevicePairedYet
    case oneDeviceAlreadyPaired
    
    func toEntity() -> UserOnBoardingPairingDeviceState {
        switch self {
        case .noDevicePairedYet:
            return .noDevicePairedYet
        case .oneDeviceAlreadyPaired:
            return .oneDeviceAlreadyPaired
        }
    }
}
