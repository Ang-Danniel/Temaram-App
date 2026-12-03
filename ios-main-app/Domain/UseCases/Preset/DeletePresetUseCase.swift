//
//  DeletePresetUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for removing a preset from the user's library.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `DeletePresetUseCase` encapsulates the single responsibility of
/// deleting a preset. Injecting this interface into Controllers decouples presentation logic from
/// repository implementations.
protocol DeletePresetUseCase {
    /// Deletes the given preset from the user's library.
    ///
    /// - Parameter preset: The preset to delete. Humie's presets can't be deleted.
    /// - Returns: A `ProcessResultData<Void>` indicating validation or deletion outcome.
    func execute(preset: PresetModel) async -> ProcessResultData<Void>
}

// MARK: - Implementation

/// The concrete implementation of `DeletePresetUseCase`.
///
/// **When to use & Use Case:**
/// Intercepts delete requests from the presentation layer to reject Humie's presets, which ship with
/// the app, and a blank identifier, which would otherwise hit the wrong endpoint.
///
/// **Usage Example:**
/// ```swift
/// let deletePresetUseCase = DeletePresetUseCaseImpl(repository: presetRepository)
/// let result = await deletePresetUseCase.execute(preset: preset)
///
/// if result.success {
///     print("Preset deleted:", result.message)
/// } else {
///     print("Delete failed:", result.message)
/// }
/// ```
class DeletePresetUseCaseImpl: DeletePresetUseCase {
    /// The repository handling remote preset operations.
    private let repository: PresetRepository

    /// Initializes `DeletePresetUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `PresetRepository` instance handling preset data operations.
    init(repository: PresetRepository) {
        self.repository = repository
    }

    /// Validates the preset and delegates deletion to `PresetRepository`.
    ///
    /// **Validation Steps:**
    /// 1. Rejects presets from Humie's collection.
    /// 2. Trims whitespace and checks for a non-empty identifier.
    /// 3. Forwards the trimmed identifier to `repository.delete`.
    ///
    /// - Parameter preset: The preset to delete.
    /// - Returns: A `ProcessResultData<Void>` encapsulating execution state and error messages.
    func execute(preset: PresetModel) async -> ProcessResultData<Void> {
        // Step 1: Humie's ship with the app and the community's belong to others
        guard preset.origin == .user else {
            return .errorObject(message: "Only your own presets can be deleted.")
        }

        // Step 2: Sanitize and validate empty identifier
        let trimmedId = preset.id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedId.isEmpty else {
            return .errorObject(message: "Preset ID cannot be empty.")
        }

        // Step 3: Execute deletion via repository layer
        return await repository.delete(id: trimmedId)
    }
}
