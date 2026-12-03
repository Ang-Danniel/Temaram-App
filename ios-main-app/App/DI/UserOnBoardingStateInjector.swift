import Swinject

struct UserOnBoardingStateInjector: Assembly {

    func assemble(container: Container) {

        container.register(UserOnBoardingStateDataSourceProtocol.self) { resolver in
            UserOnBoardingStateDataSource(api: resolver.resolve(HttpRequest.self)!)
        }
        
        container.register(UserOnBoardingStateRepository.self) { resolver in
            UserOnBoardingStateRepositoryImpl(dataSource: resolver.resolve(UserOnBoardingStateDataSourceProtocol.self)!)
        }
        
        container.register(GetUserOnBoardingPersonalizationStateUseCaseProtocol.self) { resolver in
            GetUserOnBoardingPersonalizationStateUseCase(repository: resolver.resolve(UserOnBoardingStateRepository.self)!)
        }
        
        container.register(GetUserOnBoardingPairingDeviceStateUseCaseProtocol.self) { resolver in
            GetUserOnBoardingPairingDeviceStateUseCase(repository: resolver.resolve(UserOnBoardingStateRepository.self)!)
        }
        
        container.register(FinishUserOnBoardingPersonalizationStateUseCaseProtocol.self) { resolver in
            FinishUserOnBoardingPersonalizationStateUseCase(repository: resolver.resolve(UserOnBoardingStateRepository.self)!)
        }
    }
}
