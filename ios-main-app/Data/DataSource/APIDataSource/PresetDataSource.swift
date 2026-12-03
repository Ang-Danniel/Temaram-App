//
//  PresetDataSource.swift
//  ios-main-app
//
//  Created by Danniel on 30/10/26.
//

import Foundation

// MARK: - Errors

enum PresetDataSourceError: Error {
    /// The backend has no update endpoint for presets yet.
    case updateNotAvailable
}

// MARK: - Protocol
protocol PresetDataSource {
    func create(request: CreatePresetRequest) async throws -> PresetIdDTO
    
    func getById(id: String) async throws -> PresetDetailDTO
    
    func getAll() async throws -> ListPresetDTO

    /// Presets published to everyone. `data` is a plain array here, unlike
    /// the user's list.
    func getCommunity() async throws -> [CommunityPresetDTO]

    func update(id: String, request: CreatePresetRequest) async throws -> Void
    
    func delete(id: String) async throws -> Void
}


class PresetDataSourceImpl: PresetDataSource {
    private let api: HttpRequest
    
    init(api: HttpRequest) {
        self.api = api
    }

    func create(request: CreatePresetRequest) async throws -> PresetIdDTO {
        let payload = try JSONEncoder().encode(request)
        
        let (rawData, statusCode) = try await api.post(
            endpoint: "/preset",
            body: payload,
            withoutBearer: false
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            
            let baseResponse = try decoder.decode(BaseResponse<PresetIdDTO>.self, from: rawData)

            return baseResponse.data
            
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
    
    func getById(id: String) async throws -> PresetDetailDTO {
        let (rawData, statusCode) = try await api.get(
            endpoint: "/preset/\(id)",
            withoutBearer: false
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()

            let baseResponse = try decoder.decode(BaseResponse<PresetDetailDTO>.self, from: rawData)

            return baseResponse.data
            
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }

    
    func getAll() async throws -> ListPresetDTO {
        let (rawData, statusCode) = try await api.get(
            endpoint: "/preset/",
            withoutBearer: false
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        do {
            let decoder = JSONDecoder()
            
            let baseResponse = try decoder.decode(BaseResponse<ListPresetDTO>.self, from: rawData)

            return baseResponse.data
            
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }
    
    func getCommunity() async throws -> [CommunityPresetDTO] {
        let (rawData, statusCode) = try await api.get(
            endpoint: "/preset/community",
            withoutBearer: false
        )

        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }

        do {
            return try JSONDecoder().decode(BaseResponse<[CommunityPresetDTO]>.self, from: rawData).data
        } catch is DecodingError {
            throw HttpError.decodingError
        }
    }

    func update(id: String, request: CreatePresetRequest) async throws -> Void {
        // TODO: The backend has no update endpoint for presets yet. Once it
        // does, encode `request` and send it with `api.put`, the same way
        // `create` uses `api.post`.
        throw PresetDataSourceError.updateNotAvailable
    }

    func delete(id: String) async throws -> Void {
        let (rawData, statusCode) = try await api.delete(
            endpoint: "/preset/\(id)",
            withoutBearer: false
        )
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        return
    }

}
