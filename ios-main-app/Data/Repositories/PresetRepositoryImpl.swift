//
//  PresetRepositoryImpl.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

class PresetRepositoryImpl: PresetRepository {

    /// Remote data source responsible for executing HTTP network calls for preset endpoints.
    private let dataSource: PresetDataSource
    /// Humie's presets, bundled with the app.
    private let humieDataSource: HumiePresetLocalDataSource

    init(dataSource: PresetDataSource, humieDataSource: HumiePresetLocalDataSource) {
        self.dataSource = dataSource
        self.humieDataSource = humieDataSource
    }

    func create(preset: PresetModel) async -> ProcessResultData<Void> {
        guard let request = CreatePresetRequest(preset: preset) else {
            return .errorObject(message: "Preset has no device configuration.")
        }

        do {
            _ = try await dataSource.create(request: request)
            return ProcessResultData(message: "Preset Created!", data: nil)
        } catch {
            return Self.failure(from: error)
        }
    }

    func getById(id: String) async -> ProcessResultData<PresetModel> {
        if let humiePreset = humieDataSource.preset(id: id) {
            return ProcessResultData(message: "Preset \(id) Fetched Succesfully!", data: humiePreset)
        }

        do {
            let response = try await dataSource.getById(id: id)
            return ProcessResultData(
                message: "Preset \(id) Fetched Succesfully!",
                data: response.toEntity(id: id)
            )
        } catch {
            return Self.failure(from: error)
        }
    }

    func getAll() async -> ProcessResultData<[PresetModel]> {
        let humiePresets = humieDataSource.presets()

        // Loaded together. The community list is extra: if it fails, the
        // library still shows the user's presets.
        let dataSource = dataSource
        async let communityTask = try? dataSource.getCommunity()

        do {
            let response = try await dataSource.getAll()
            let userPresets = response.presets.map { $0.toEntity() }
            // The user's own published presets are in both lists; theirs wins.
            let userIDs = Set(userPresets.map(\.id))
            let communityPresets = (await communityTask ?? [])
                .map { $0.toEntity() }
                .filter { !userIDs.contains($0.id) }
            return ProcessResultData(
                message: "Presets Fetched Succesfully!",
                data: humiePresets + userPresets + communityPresets
            )
        } catch {
            // Humie's presets don't need the network, so the library still
            // has something to show. No exception, so the readable message
            // is the one shown rather than the error's own description.
            return ProcessResultData(
                message: Self.message(for: error),
                success: false,
                data: humiePresets
            )
        }
    }

    func update(preset: PresetModel) async -> ProcessResultData<Void> {
        guard let request = CreatePresetRequest(preset: preset) else {
            return .errorObject(message: "Preset has no device configuration.")
        }

        do {
            try await dataSource.update(id: preset.id, request: request)
            return ProcessResultData(message: "Preset Updated!", data: nil)
        } catch {
            return Self.failure(from: error)
        }
    }

    func delete(id: String) async -> ProcessResultData<Void> {
        do {
            try await dataSource.delete(id: id)
            return ProcessResultData(message: "Presets Delete Succesfully!", data: nil)
        } catch {
            return Self.failure(from: error)
        }
    }

    // MARK: - Error Mapping

    /// Turns an error from the data source into a failed result.
    private static func failure<T>(from error: Error) -> ProcessResultData<T> {
        // No exception for the missing endpoint, so its message is the one shown.
        if case PresetDataSourceError.updateNotAvailable = error {
            return .errorObject(message: message(for: error))
        }
        return .errorObject(message: message(for: error), exception: error)
    }

    /// A message for the user explaining what went wrong.
    private static func message(for error: Error) -> String {
        switch error {
        case PresetDataSourceError.updateNotAvailable:
            return "Editing presets isn't available yet."

        case let httpError as HttpError:
            // Handle specific HTTP protocol & API status errors (analogous to ServerException in Dart)
            switch httpError {
            case .unauthorized:
                return "Your session has expired. Please sign in again."
            case .badResponse(let statusCode):
                return "Server error occurred (\(statusCode)). Please try again later."
            case .decodingError:
                return "Failed to parse data format from server."
            case .invalidUrl:
                return "Invalid API endpoint address."
            }

        case is URLError:
            return "Failed to connect to the network. Please check your internet connection."

        default:
            return "An unexpected error occurred: \(error.localizedDescription)"
        }
    }
}
