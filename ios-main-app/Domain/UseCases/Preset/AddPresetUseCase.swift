//
//  AddPresetUseCase.swift
//  ios-main-app
//
//  Created by Danniel on 03/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for saving a new preset to the user's library.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `AddPresetUseCase` encapsulates the single responsibility of
/// creating a preset. Injecting this interface into Controllers decouples presentation logic from
/// repository implementations.
protocol AddPresetUseCase {
    /// Validates the preset and saves it.
    ///
    /// - Parameter preset: The preset built from the user's lamp, vial, and speaker settings.
    /// - Returns: A `ProcessResultData<Void>` indicating validation or creation outcome.
    func execute(preset: PresetModel) async -> ProcessResultData<Void>
}

// MARK: - Implementation

/// The concrete implementation of `AddPresetUseCase`.
///
/// **When to use & Use Case:**
/// Intercepts create requests from the Controller to validate the preset name before calling the
/// data layer, so an empty name never reaches the API.
///
/// **Usage Example:**
/// ```swift
/// let addPresetUseCase = AddPresetUseCaseImpl(repository: presetRepository)
/// let result = await addPresetUseCase.execute(preset: preset)
///
/// if result.success {
///     print("Preset saved:", result.message)
/// } else {
///     print("Preset rejected:", result.message)
/// }
/// ```
class AddPresetUseCaseImpl: AddPresetUseCase {
    /// The repository handling remote preset operations.
    private let repository: PresetRepository

    /// Initializes `AddPresetUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `PresetRepository` instance handling preset data operations.
    init(repository: PresetRepository) {
        self.repository = repository
    }

    /// Validates the preset and delegates creation to `PresetRepository`.
    ///
    /// **Validation Steps:**
    /// 1. Trims whitespace and checks for a non-empty preset name.
    /// 2. Checks the preset carries its device configuration.
    /// 3. Forwards the preset, with its trimmed name, to `repository.create`.
    ///
    /// - Parameter preset: The preset to save.
    /// - Returns: A `ProcessResultData<Void>` encapsulating execution state and error messages.
    func execute(preset: PresetModel) async -> ProcessResultData<Void> {
        // Step 1: Sanitize and validate empty preset name
        let trimmedName = preset.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return .errorObject(message: "Preset name cannot be empty.")
        }

        // Step 2: A preset can't be saved without what it sets on each device
        guard preset.control != nil else {
            return .errorObject(message: "Preset has no device configuration.")
        }

        // Step 3: Execute creation via repository layer
        var sanitizedPreset = preset
        sanitizedPreset.title = trimmedName
        return await repository.create(preset: sanitizedPreset)
    }
}
