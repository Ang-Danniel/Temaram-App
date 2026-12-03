import Foundation

protocol GetUserOnBoardingPairingDeviceStateUseCaseProtocol {
    func execute() async -> ProcessResultData<UserOnBoardingPairingDeviceState>
}

class GetUserOnBoardingPairingDeviceStateUseCase: GetUserOnBoardingPairingDeviceStateUseCaseProtocol {
    
    private let repository: UserOnBoardingStateRepository
    
    init(repository: UserOnBoardingStateRepository) {
        self.repository = repository
    }
    
    func execute() async -> ProcessResultData<UserOnBoardingPairingDeviceState> {
        return await repository.getUserOnBoardingPairingDeviceState()
    }
}
