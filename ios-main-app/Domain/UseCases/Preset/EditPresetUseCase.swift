//
//  EditPresetUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for saving changes to a preset in the user's library, such as its name or
/// whether it's a favorite.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `EditPresetUseCase` encapsulates the single responsibility of
/// updating a preset. Injecting this interface into view models decouples presentation logic from
/// repository implementations.
protocol EditPresetUseCase {
    /// Validates the preset and saves its changes.
    ///
    /// - Parameter preset: The preset with its changes applied.
    /// - Returns: A `ProcessResultData<Void>` indicating validation or update outcome.
    func execute(preset: PresetModel) async -> ProcessResultData<Void>
}

// MARK: - Implementation

/// The concrete implementation of `EditPresetUseCase`.
///
/// **When to use & Use Case:**
/// Intercepts update requests from the presentation layer to reject Humie's presets, which ship with
/// the app, and presets that would reach the API without a name or device configuration.
///
/// **Usage Example:**
/// ```swift
/// let editPresetUseCase = EditPresetUseCaseImpl(repository: presetRepository)
/// var preset = preset
/// preset.isFavorite.toggle()
/// let result = await editPresetUseCase.execute(preset: preset)
///
/// if !result.success {
///     print("Update failed:", result.message)
/// }
/// ```
class EditPresetUseCaseImpl: EditPresetUseCase {
    /// The repository handling remote preset operations.
    private let repository: PresetRepository

    /// Initializes `EditPresetUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `PresetRepository` instance handling preset data operations.
    init(repository: PresetRepository) {
        self.repository = repository
    }

    /// Validates the preset and delegates the update to `PresetRepository`.
    ///
    /// **Validation Steps:**
    /// 1. Rejects presets from Humie's collection.
    /// 2. Trims whitespace and checks for a non-empty preset name.
    /// 3. Checks the preset carries its device configuration.
    /// 4. Forwards the preset, with its trimmed name, to `repository.update`.
    ///
    /// - Parameter preset: The preset to save.
    /// - Returns: A `ProcessResultData<Void>` encapsulating execution state and error messages.
    func execute(preset: PresetModel) async -> ProcessResultData<Void> {
        // Step 1: Humie's ship with the app and the community's belong to others
        guard preset.origin == .user else {
            return .errorObject(message: "Only your own presets can be edited.")
        }

        // Step 2: Sanitize and validate empty preset name
        let trimmedName = preset.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return .errorObject(message: "Preset name cannot be empty.")
        }

        // Step 3: The update sends the whole preset, device configuration included
        guard preset.control != nil else {
            return .errorObject(message: "Preset has no device configuration.")
        }

        // Step 4: Execute update via repository layer
        var sanitizedPreset = preset
        sanitizedPreset.title = trimmedName
        return await repository.update(preset: sanitizedPreset)
    }
}
