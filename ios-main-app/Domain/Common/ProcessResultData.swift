//
//  ProcessResultData.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 01/11/26.
//

import Foundation

/// A generic wrapper representing the result of an operation or process execution.
///
/// **When to use & Use Case:**
/// Use `ProcessResultData<T>` across application layers to encapsulate operational outcomes,
/// carrying an optional payload of generic type `T`, success/failure status flags, error exceptions,
/// and descriptive messages.
///
/// **Usage Example:**
/// ```swift
/// struct Profile { let username: String }
///
/// // 1. Standard Success Instance
/// let profile = Profile(username: "nazwa")
/// let successResult = ProcessResultData(message: "Data fetched successfully", data: profile)
///
/// // 2. Factory Error Instance
/// let errorResult = ProcessResultData<Profile>.errorObject(
///     message: "Failed to connect to backend",
///     exception: HttpError.badResponse(statusCode: 500)
/// )
///
/// // 3. Empty Object Instance
/// let emptyResult = ProcessResultData<Profile>.emptyObject(
///     success: false,
///     message: "No user found"
/// )
/// ```
struct ProcessResultData<T> {
    
    /// Indicates whether the process executed successfully. Defaults to `true`.
    let success: Bool
    
    /// Optional `Error` captured during process execution.
    let exception: Error?
    
    /// Internal backing storage for the descriptive message string.
    private let _message: String
    
    /// The resulting payload of generic type `T`.
    let data: T?
    
    /// A descriptive message accompanying the process result.
    ///
    /// **Behavior:**
    /// Returns the localized description of `exception` if present; otherwise returns `_message`.
    var message: String {
        if let exception = exception {
            return exception.localizedDescription
        }
        return _message
    }
    
    // MARK: - Initializer
    
    /// Initializes a new `ProcessResultData` instance.
    ///
    /// **When to use & Use Case:**
    /// Call this primary initializer when creating a custom result instance with explicit parameters
    /// or when constructing a standard successful result containing a payload.
    ///
    /// **Usage Example:**
    /// ```swift
    /// struct User { let id: String; let name: String }
    /// let user = User(id: "USR-01", name: "Nazwa Sapta")
    ///
    /// // Standard successful result with data payload
    /// let result = ProcessResultData(
    ///     message: "User profile loaded successfully",
    ///     success: true,
    ///     data: user
    /// )
    /// ```
    /// - Parameters:
    ///   - message: Descriptive message accompanying the process result.
    ///   - success: Status flag indicating operation outcome. Defaults to `true`.
    ///   - data: Optional payload data of generic type `T`. Defaults to `nil`.
    ///   - exception: Optional `Error` encountered during process execution. Defaults to `nil`.
    init(
        message: String,
        success: Bool = true,
        data: T? = nil,
        exception: Error? = nil
    ) {
        self._message = message
        self.success = success
        self.data = data
        self.exception = exception
    }
    
    // MARK: - Static Factory Methods
    
    /// Creates an instance of `ProcessResultData` representing an empty object without payload data.
    ///
    /// **When to use & Use Case:**
    /// Use this factory method when an operation completes (or fails intentionally) without producing
    /// any data payload, such as a database query returning no matching records or an unauthenticated check.
    ///
    /// **Usage Example:**
    /// ```swift
    /// // Creating an empty result indicating no local session found
    /// let emptyResult = ProcessResultData<User>.emptyObject(
    ///     success: false,
    ///     message: "No active user session in local storage"
    /// )
    ///
    /// if !emptyResult.success {
    ///     print("Message:", emptyResult.message) // "No active user session in local storage"
    /// }
    /// ```
    /// - Parameters:
    ///   - success: Status flag indicating operation outcome.
    ///   - message: Descriptive message accompanying the empty result.
    /// - Returns: A `ProcessResultData` instance with `data` set to `nil`.
    static func emptyObject(
        success: Bool,
        message: String
    ) -> ProcessResultData<T> {
        return ProcessResultData(
            message: message,
            success: success,
            data: nil,
            exception: nil
        )
    }
    
    /// Creates an instance of `ProcessResultData` representing a failed operation.
    ///
    /// **When to use & Use Case:**
    /// Use this factory method when catching an error or exception during an execution pipeline
    /// (e.g., inside a Repository or Use Case layer) to wrap and return a standardized failure state.
    ///
    /// **Usage Example:**
    /// ```swift
    /// do {
    ///     let user = try await authRepository.fetchProfile()
    /// } catch let error {
    ///     let failureResult = ProcessResultData<User>.errorObject(
    ///         message: "Failed to fetch user profile",
    ///         exception: error
    ///     )
    ///     print("Success:", failureResult.success) // false
    ///     print("Error Message:", failureResult.message) // Error localized description
    /// }
    /// ```
    /// - Parameters:
    ///   - message: Descriptive error message.
    ///   - exception: Optional `Error` instance explaining the failure cause. Defaults to `nil`.
    /// - Returns: A `ProcessResultData` instance configured with `success = false`.
    static func errorObject(
        message: String,
        exception: Error? = nil
    ) -> ProcessResultData<T> {
        return ProcessResultData(
            message: message,
            success: false,
            data: nil,
            exception: exception
        )
    }
    
    /// Creates an instance of `ProcessResultData` by mapping a dictionary payload using a custom closure.
    ///
    /// **When to use & Use Case:**
    /// Use this factory method when receiving raw JSON dictionaries `[String: Any]` from legacy APIs
    /// or dynamic network calls and mapping them directly into domain entities of generic type `T`.
    ///
    /// **Usage Example:**
    /// ```swift
    /// struct Product {
    ///     let id: Int
    ///     let title: String
    /// }
    ///
    /// let rawDict: [String: Any] = [
    ///     "id": 101,
    ///     "title": "MacBook Pro M3"
    /// ]
    ///
    /// let productResult = ProcessResultData<Product>.fromMap(
    ///     rawDict,
    ///     fromJsonT: { map in
    ///         Product(
    ///             id: map["id"] as? Int ?? 0,
    ///             title: map["title"] as? String ?? ""
    ///         )
    ///     },
    ///     success: true,
    ///     message: "Product mapped successfully"
    /// )
    ///
    /// print(productResult.data?.title ?? "") // "MacBook Pro M3"
    /// ```
    /// - Parameters:
    ///   - json: Dictionary `[String: Any]` containing raw payload fields.
    ///   - fromJsonT: Mapping closure converting `[String: Any]` into generic domain type `T`.
    ///   - success: Status flag indicating operation outcome. Defaults to `true`.
    ///   - message: Descriptive message accompanying the result. Defaults to `"Process result default value"`.
    /// - Returns: A `ProcessResultData` instance containing the mapped generic data.
    static func fromMap(
        _ json: [String: Any],
        fromJsonT: ([String: Any]) -> T,
        success: Bool = true,
        message: String = "Process result default value"
    ) -> ProcessResultData<T> {
        return ProcessResultData(
            message: message,
            success: success,
            data: fromJsonT(json),
            exception: nil
        )
    }
}
