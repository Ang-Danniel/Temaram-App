//
//  ScheduleDataSource.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 03/11/26.
//

import Foundation

protocol UserOnBoardingStateDataSourceProtocol {
    
    func getUserOnBoardingPersonalizationState() async throws -> UserOnBoardingPersonalizationStateDTO
    
    func finishUserOnBoardingPersonalizationState() async throws -> Void
    
    func getUserOnBoardingPairingDeviceState() async throws -> UserOnBoardingPairingDeviceStateDTO
}


class UserOnBoardingStateDataSource: UserOnBoardingStateDataSourceProtocol {
    private let api: HttpRequest
    
    init(api: HttpRequest) {
        self.api = api
    }

    func getUserOnBoardingPersonalizationState() async throws -> UserOnBoardingPersonalizationStateDTO {
        let (rawData, statusCode) = try await api.get(
            endpoint: "/user/onboarding"
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            
            // Decodes the standard JSON envelope { error, message, data: { length, devices: [...] } }
            let baseResponse = try decoder.decode(BaseResponse<UserOnBoardingPersonalizationDTO>.self, from: rawData)
            
            if baseResponse.data.completeOnboarding {
                return .finishPersonalization
            } else {
                return .needsPersonalization
            }
            
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
    
    func finishUserOnBoardingPersonalizationState() async throws {
        let (_, statusCode) = try await api.post(
            endpoint: "/user/onboarding",
            body: nil
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        return
    }
    
    // Using list of device to determine if it needs pairing phase or not, can be changed later
    func getUserOnBoardingPairingDeviceState() async throws -> UserOnBoardingPairingDeviceStateDTO {
        let (rawData, statusCode) = try await api.get(
            endpoint: "/devices"
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            
            // Decodes the standard JSON envelope { error, message, data: { length, devices: [...] } }
            let baseResponse = try decoder.decode(BaseResponse<DeviceListResponse>.self, from: rawData)
            
            if baseResponse.data.devices.isEmpty {
                return .noDevicePairedYet
            } else {
                return .oneDeviceAlreadyPaired
            }
            
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
}
