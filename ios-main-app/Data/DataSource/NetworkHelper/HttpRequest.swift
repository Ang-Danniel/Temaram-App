//
//  HttpRequest.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 30/10/26.
//

import Foundation

/// The main helper for performing network requests returning raw `Data` payload and HTTP status code.
///
/// `HttpRequest` automatically checks token expiration via `TokenManager` and injects the
/// `Authorization` header when required. All requests return a tuple containing raw `Data`
/// and the HTTP `statusCode`, allowing callers to handle status checks and decoding at higher layers.
///
/// **Usage Example:**
/// ```swift
/// let tokenManager = TokenManager(token: existingToken)
/// let api = HttpRequest(baseUrl: "[https://api.example.com/v1](https://api.example.com/v1)", tokenManager: tokenManager)
///
/// do {
///     // Unauthenticated POST request returning raw Data and status code
///     let (rawData, statusCode) = try await api.post(
///         endpoint: "/auth/login",
///         body: loginPayloadData,
///         withoutBearer: true
///     )
///     print("HTTP Status Code:", statusCode)
///     let response = try JSONDecoder().decode(TokenResponse.self, from: rawData)
/// } catch {
///     print(error)
/// }
/// ```
class HttpRequest {
    private let baseUrl: String
    private let tokenManager: TokenManager
    private let session: URLSession
    
    /// Initializes the `HttpRequest` helper.
    ///
    /// - Parameters:
    ///   - baseUrl: The base URL for the API (e.g., `"https://api.example.com"`).
    ///   - tokenManager: An instance of `TokenManager` to handle authorization automatically.
    ///   - session: The `URLSession` instance to execute requests. Defaults to `.shared`.
    init(baseUrl: String, tokenManager: TokenManager, session: URLSession = .shared) {
        self.baseUrl = baseUrl
        self.tokenManager = tokenManager
        self.session = session
    }
    
    /// The core execution pipeline for HTTP requests.
    ///
    /// Handles token lifecycle checks, URL request assembly, header injection, network execution,
    /// and HTTP status code validation. Returns raw `Data` and the HTTP status code.
    ///
    /// - Parameters:
    ///   - endpoint: The relative API path (e.g., `"/users/1"`).
    ///   - method: The HTTP method (`.get`, `.post`, `.put`, `.delete`).
    ///   - body: Optional raw payload `Data` to be attached to the request body.
    ///   - headers: Additional custom HTTP headers. Defaults to `nil`.
    ///   - withoutBearer: Set to `true` to bypass token validation and exclude authorization headers. Defaults to `false`.
    /// - Returns: A tuple containing the raw response `data` and the HTTP `statusCode`.
    /// - Throws: An `HttpError` if the URL is invalid, token refresh fails, network fails, or HTTP status is non-2xx.
    func requestProcess(
        endpoint: String,
        method: HttpMethod,
        body: Data? = nil,
        headers: [String: String]? = nil,
        withoutBearer: Bool = false
    ) async throws -> (data: Data, statusCode: Int) {
        
        // 1. Automatic Token Validation and Refresh (Only if Bearer Auth is required)
        if !withoutBearer {
            if tokenManager.isTokenExpired() {
                try await tokenManager.refreshToken()
            }
        }
        
        // 2. URL Preparation
        guard let url = URL(string: baseUrl + endpoint) else {
            throw HttpError.invalidUrl
        }
        
        // 3. Request Assembly
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.httpBody = body
        
        // Inject Default Headers
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Inject Bearer Header only when withoutBearer is false
        if !withoutBearer, let currentToken = tokenManager.getToken() {
            request.setValue("Bearer \(currentToken.access)", forHTTPHeaderField: "Authorization")
        }
        
        // Inject Custom Headers
        headers?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // 4. Network Request Execution
        logRequest(request)
        let startedAt = Date()

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            logFailure(request, error: error, startedAt: startedAt)
            throw error
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw HttpError.badResponse(statusCode: 0)
        }

        let statusCode = httpResponse.statusCode
        logResponse(request, statusCode: statusCode, data: data, startedAt: startedAt)

        if statusCode == 401 {
            throw HttpError.unauthorized
        }
        
        guard (200...299).contains(statusCode) else {
            throw HttpError.badResponse(statusCode: statusCode)
        }
        
        // 5. Return Raw Data along with HTTP Status Code
        return (data: data, statusCode: statusCode)
    }
    
    // MARK: - Masking Functions
    
    /// Performs an HTTP GET request and returns raw response `Data` and the HTTP status code.
    ///
    /// **Usage Example:**
    /// ```swift
    /// let (rawData, statusCode) = try await httpRequest.get(endpoint: "/profile")
    /// print("Status:", statusCode)
    /// let user = try JSONDecoder().decode(UserProfile.self, from: rawData)
    /// ```
    /// - Parameters:
    ///   - endpoint: The relative API endpoint path.
    ///   - headers: Additional custom headers (optional).
    ///   - withoutBearer: Set to `true` to disable authorization headers. Defaults to `false`.
    /// - Returns: A tuple containing raw response `data` and the HTTP `statusCode`.
    /// - Throws: An `HttpError` if the HTTP request or network execution fails.
    func get(
        endpoint: String,
        headers: [String: String]? = nil,
        withoutBearer: Bool = false
    ) async throws -> (data: Data, statusCode: Int) {
        return try await requestProcess(
            endpoint: endpoint,
            method: .get,
            headers: headers,
            withoutBearer: withoutBearer
        )
    }
    
    /// Performs an HTTP POST request and returns raw response `Data` and the HTTP status code.
    ///
    /// **Usage Example:**
    /// ```swift
    /// let (rawData, statusCode) = try await httpRequest.post(
    ///     endpoint: "/auth/login",
    ///     body: payloadData,
    ///     withoutBearer: true
    /// )
    /// print("Status:", statusCode)
    /// ```
    /// - Parameters:
    ///   - endpoint: The relative API endpoint path.
    ///   - body: Payload `Data` to be sent in the request body.
    ///   - headers: Additional custom headers (optional).
    ///   - withoutBearer: Set to `true` to disable authorization headers. Defaults to `false`.
    /// - Returns: A tuple containing raw response `data` and the HTTP `statusCode`.
    /// - Throws: An `HttpError` if the HTTP request or network execution fails.
    func post(
        endpoint: String,
        body: Data?,
        headers: [String: String]? = nil,
        withoutBearer: Bool = false
    ) async throws -> (data: Data, statusCode: Int) {
        return try await requestProcess(
            endpoint: endpoint,
            method: .post,
            body: body,
            headers: headers,
            withoutBearer: withoutBearer
        )
    }
    
    /// Performs an HTTP PUT request and returns raw response `Data` and the HTTP status code.
    ///
    /// **Usage Example:**
    /// ```swift
    /// let (rawData, statusCode) = try await httpRequest.put(
    ///     endpoint: "/users/1/profile",
    ///     body: updatedProfileData
    /// )
    /// ```
    /// - Parameters:
    ///   - endpoint: The relative API endpoint path.
    ///   - body: Payload `Data` representing the replacement resource.
    ///   - headers: Additional custom headers (optional).
    ///   - withoutBearer: Set to `true` to disable authorization headers. Defaults to `false`.
    /// - Returns: A tuple containing raw response `data` and the HTTP `statusCode`.
    /// - Throws: An `HttpError` if the HTTP request or network execution fails.
    func put(
        endpoint: String,
        body: Data?,
        headers: [String: String]? = nil,
        withoutBearer: Bool = false
    ) async throws -> (data: Data, statusCode: Int) {
        return try await requestProcess(
            endpoint: endpoint,
            method: .put,
            body: body,
            headers: headers,
            withoutBearer: withoutBearer
        )
    }
    
    /// Performs an HTTP DELETE request and returns raw response `Data` and the HTTP status code.
    ///
    /// **Usage Example:**
    /// ```swift
    /// let (rawData, statusCode) = try await httpRequest.delete(endpoint: "/posts/42")
    /// ```
    /// - Parameters:
    ///   - endpoint: The relative API endpoint path.
    ///   - body: Optional body payload `Data`. Defaults to `nil`.
    ///   - headers: Additional custom headers (optional).
    ///   - withoutBearer: Set to `true` to disable authorization headers. Defaults to `false`.
    /// - Returns: A tuple containing raw response `data` and the HTTP `statusCode`.
    /// - Throws: An `HttpError` if the HTTP request or network execution fails.
    func delete(
        endpoint: String,
        body: Data? = nil,
        headers: [String: String]? = nil,
        withoutBearer: Bool = false
    ) async throws -> (data: Data, statusCode: Int) {
        return try await requestProcess(
            endpoint: endpoint,
            method: .delete,
            body: body,
            headers: headers,
            withoutBearer: withoutBearer
        )
    }
}

// MARK: - Debug Logging

/// Prints each request and its response to the console. Debug builds only, so
/// nothing is logged in release.
private extension HttpRequest {
    func logRequest(_ request: URLRequest) {
        #if DEBUG
        var lines = ["🌐 [HTTP] ➡️ \(request.httpMethod ?? "?") \(request.url?.absoluteString ?? "-")"]
        // The bearer token is masked so it never ends up in the console.
        let headers = (request.allHTTPHeaderFields ?? [:])
            .map { key, value in "\(key): \(key == "Authorization" ? "Bearer ••••" : value)" }
            .sorted()
        if !headers.isEmpty {
            lines.append("   Headers: \(headers.joined(separator: ", "))")
        }
        if let body = request.httpBody {
            lines.append("   Body: \(Self.describe(body))")
        }
        print(lines.joined(separator: "\n"))
        #endif
    }

    func logResponse(_ request: URLRequest, statusCode: Int, data: Data, startedAt: Date) {
        #if DEBUG
        let icon = (200...299).contains(statusCode) ? "✅" : "❌"
        print("""
        🌐 [HTTP] \(icon) \(statusCode) \(request.httpMethod ?? "?") \(request.url?.absoluteString ?? "-") \
        (\(Self.milliseconds(since: startedAt)) ms)
           Body: \(Self.describe(data))
        """)
        #endif
    }

    func logFailure(_ request: URLRequest, error: Error, startedAt: Date) {
        #if DEBUG
        print("""
        🌐 [HTTP] ⚠️ \(request.httpMethod ?? "?") \(request.url?.absoluteString ?? "-") \
        failed after \(Self.milliseconds(since: startedAt)) ms: \(error.localizedDescription)
        """)
        #endif
    }

    /// Pretty-printed JSON when possible, otherwise the raw text or byte count.
    static func describe(_ data: Data) -> String {
        if data.isEmpty { return "<empty>" }
        if let json = try? JSONSerialization.jsonObject(with: data),
           let pretty = try? JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys]),
           let text = String(data: pretty, encoding: .utf8) {
            return text
        }
        return String(data: data, encoding: .utf8) ?? "<\(data.count) bytes>"
    }

    static func milliseconds(since start: Date) -> Int {
        Int(Date().timeIntervalSince(start) * 1000)
    }
}
