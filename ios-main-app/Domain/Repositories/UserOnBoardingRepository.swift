import Foundation

protocol UserOnBoardingStateRepository {
        
    func getUserOnBoardingPersonalizationState() async -> ProcessResultData<UserOnBoardingPersonalizationState>
    
    func finishUserOnBoardingPersonalizationState() async -> ProcessResultData<Void>
    
    func getUserOnBoardingPairingDeviceState() async -> ProcessResultData<UserOnBoardingPairingDeviceState>
    
}
