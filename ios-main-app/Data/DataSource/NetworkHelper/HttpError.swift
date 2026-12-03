//
//  HttpError.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

/// An enumeration defining the various errors that might occur during an HTTP request lifecycle.
///
/// This enum conforms to the standard Swift `Error` protocol, allowing it to be thrown by async functions
/// and caught in `do-catch` blocks. It helps in identifying exactly at which stage the network request failed.
enum HttpError: Error {
    
    /// Triggered when the provided URL string cannot be converted into a valid `URL` object.
    ///
    /// **When it happens:**
    /// Occurs right before the request is assembled.
    ///
    /// **Use Case:**
    /// Usually happens if the `baseUrl` or `endpoint` contains invalid characters, spaces that aren't percent-encoded, or if the string is empty.
    ///
    /// **Example:**
    /// ```swift
    /// let urlString = "[https://api.example.com/user](https://api.example.com/user) profile" // Contains an invalid space
    /// ```
    case invalidUrl
    
    /// Triggered when the server responds, but the HTTP status code is outside the successful `200...299` range.
    ///
    /// **When it happens:**
    /// Occurs after the network response is received but before the data is decoded. (Note: Status code `401` is handled separately by `.unauthorized`).
    ///
    /// **Use Case:**
    /// Use this to capture server-side errors (like `500 Internal Server Error`) or client-side bad requests (like `400 Bad Request`, `403 Forbidden`, or `404 Not Found`). The associated `statusCode` value allows you to handle specific errors dynamically.
    ///
    /// - Parameter statusCode: The exact HTTP status code returned by the server.
    case badResponse(statusCode: Int)
    
    /// Triggered when the JSON data returned by the server cannot be mapped to your expected `Decodable` model.
    ///
    /// **When it happens:**
    /// Occurs during the final step when `JSONDecoder().decode(T.self, from: data)` is executed.
    ///
    /// **Use Case:**
    /// This is common when the backend changes their API schema, a required JSON key is missing, or a data type mismatches (e.g., expecting an `Int` but receiving a `String`).
    case decodingError
    
    /// Triggered specifically when the server returns a `401 Unauthorized` status code.
    ///
    /// **When it happens:**
    /// Occurs immediately after the network response is received and the status code is exactly `401`.
    ///
    /// **Use Case:**
    /// Use this to trigger a global "Force Logout" flow in your app. It indicates that the access token is invalid, missing, or the refresh token process also failed, meaning the user must log in again.
    case unauthorized
}
