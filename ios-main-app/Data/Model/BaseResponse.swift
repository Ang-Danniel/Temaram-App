//
//  BaseResponse.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 01/11/26.
//


import Foundation

/// A generic Data Transfer Object (DTO) wrapper that mirrors the standard backend API JSON envelope.
///
/// **When to use & Use Case:**
/// Placed inside the Data Layer to handle JSON responses structured with common metadata 
/// fields (`error`, `message`) alongside the generic payload `data`.
///
/// **Usage Example:**
/// ```swift
/// let response = try decoder.decode(BaseResponse<UserDataResponse>.self, from: data)
/// let userData = response.data
/// ```
struct BaseResponse<T: Decodable>: Decodable {
    /// Indicates whether the API request encountered a logical error on the server.
    let error: Bool
    
    /// The descriptive message returned by the server.
    let message: String
    
    /// The decoded payload of generic type `T`.
    let data: T
}
