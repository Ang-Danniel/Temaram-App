import Foundation

protocol GetUserOnBoardingPersonalizationStateUseCaseProtocol {
    func execute() async -> ProcessResultData<UserOnBoardingPersonalizationState>
}

class GetUserOnBoardingPersonalizationStateUseCase: GetUserOnBoardingPersonalizationStateUseCaseProtocol {
    
    private let repository: UserOnBoardingStateRepository
    
    init(repository: UserOnBoardingStateRepository) {
        self.repository = repository
    }
    
    func execute() async -> ProcessResultData<UserOnBoardingPersonalizationState> {
        // No input parameters needed; delegate directly to repository
        return await repository.getUserOnBoardingPersonalizationState()
    }
}
