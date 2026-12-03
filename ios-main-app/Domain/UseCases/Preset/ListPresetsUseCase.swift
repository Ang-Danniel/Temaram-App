//
//  ListPresetUseCase.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 04/11/26.
//

import Foundation

// MARK: - Protocol

/// A Use Case contract for fetching the list of all available preset summaries in the user's library.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Domain Layer**, `ListPresetUseCase` encapsulates the single responsibility of
/// retrieving the user's saved presets without their heavy nested configurations.
/// Injecting this interface into Controllers decouples presentation logic from repository implementations.
protocol ListPresetsUseCase {
    
    /// Fetches all preset summaries belonging to the user.
    ///
    /// - Returns: A `ProcessResultData<[PresetModel]>` carrying the basic preset items on success.
    func execute() async -> ProcessResultData<[PresetModel]>
}

// MARK: - Implementation

/// The concrete implementation of `ListPresetUseCase`.
///
/// **When to use & Use Case:**
/// Called by library and home screen Controllers to load the user's preset list (e.g., for a dropdown menu,
/// picker, or summary grid). This endpoint is lightweight as it only returns basic metadata.
///
/// **Usage Example:**
/// ```swift
/// let listPresetUseCase = ListPresetUseCaseImpl(repository: presetRepository)
/// let result = await listPresetUseCase.execute()
///
/// if result.success, let presets = result.data {
///     print("Loaded \(presets.count) presets")
/// } else {
///     print("Load failed:", result.message)
/// }
/// ```
class ListPresetsUseCaseImpl: ListPresetsUseCase {
    
    /// The repository handling remote preset operations.
    private let repository: PresetRepository

    /// Initializes `ListPresetUseCaseImpl` with its required repository dependency.
    ///
    /// - Parameter repository: The `PresetRepository` instance handling preset data operations.
    init(repository: PresetRepository) {
        self.repository = repository
    }

    /// Fetches the preset summaries directly from the repository layer.
    ///
    /// **Execution Steps:**
    /// 1. Calls `repository.getAll()` to retrieve the array of `PresetModel` domain entities.
    /// 2. Returns the result directly to the presentation layer for UI rendering.
    ///
    /// - Returns: A `ProcessResultData<[PresetModel]>` encapsulating execution state and error messages.
    func execute() async -> ProcessResultData<[PresetModel]> {
        // Delegate directly to the repository since no input validation is required
        return await repository.getAll()
    }
}
