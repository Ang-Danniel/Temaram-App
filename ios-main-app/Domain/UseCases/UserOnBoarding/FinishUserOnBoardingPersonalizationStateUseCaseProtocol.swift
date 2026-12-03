//
//  FinishUserOnBoardingPersonalizationStateUseCaseProtocol.swift
//  ios-main-app
//
//  Created by Danniel on 21/11/26.
//


import Foundation

protocol FinishUserOnBoardingPersonalizationStateUseCaseProtocol {
    func execute() async -> ProcessResultData<Void>
}

class FinishUserOnBoardingPersonalizationStateUseCase: FinishUserOnBoardingPersonalizationStateUseCaseProtocol {
    
    private let repository: UserOnBoardingStateRepository
    
    init(repository: UserOnBoardingStateRepository) {
        self.repository = repository
    }
    
    func execute() async -> ProcessResultData<Void> {
        return await repository.finishUserOnBoardingPersonalizationState()
    }
}
