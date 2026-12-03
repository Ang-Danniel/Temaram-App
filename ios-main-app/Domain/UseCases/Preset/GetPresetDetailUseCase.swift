//
//  GetPresetDetailUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 04/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for fetching the comprehensive configuration details of a specific preset.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `GetPresetDetailUseCase` encapsulates the responsibility of
/// loading heavy configurations (lamp, vial, and speaker settings) for a single preset.
protocol GetPresetDetailUseCase {
    
    /// Fetches the detailed configuration of a preset by its identifier.
    ///
    /// - Parameter presetId: The unique identifier of the target preset.
    /// - Returns: A `ProcessResultData<PresetModel>` carrying the preset with its `control` filled in on success.
    func execute(presetId: String) async -> ProcessResultData<PresetModel>
}

// MARK: - Implementation

/// The concrete implementation of `GetPresetDetailUseCase`.
///
/// **When to use & Use Case:**
/// Called when a user selects a specific preset card to edit, view its detailed configuration, or
/// apply it to a device. Validates the ID before invoking the repository.
///
/// **Usage Example:**
/// ```swift
/// let getDetailUseCase = GetPresetDetailUseCaseImpl(repository: presetRepository)
/// let result = await getDetailUseCase.execute(presetId: "preset_123")
///
/// if result.success, let detail = result.data {
///     print("Lamp Color: \(detail.control?.lamp.color)")
/// }
/// ```
class GetPresetDetailUseCaseImpl: GetPresetDetailUseCase {
    
    /// The repository handling remote preset operations.
    private let repository: PresetRepository

    /// Initializes `GetPresetDetailUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `PresetRepository` instance handling preset data operations.
    init(repository: PresetRepository) {
        self.repository = repository
    }

    /// Validates the preset identifier and fetches its detail from the repository.
    ///
    /// **Execution Steps:**
    /// 1. Trims whitespace and validates that the `presetId` is not empty.
    /// 2. Calls `repository.getById(id:)` to fetch the deep configuration model.
    /// 3. Returns the `PresetModel`, with its device configuration, to the presentation layer.
    ///
    /// - Parameter presetId: The raw string identifier of the preset.
    /// - Returns: A `ProcessResultData<PresetModel>` encapsulating execution state and error messages.
    func execute(presetId: String) async -> ProcessResultData<PresetModel> {
        let trimmedId = presetId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty else {
            return .errorObject(message: "Invalid Preset ID.")
        }
        
        return await repository.getById(id: trimmedId)
    }
}