//
//  KeychainHelper.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 02/11/26.
//

import Foundation
import Security

/// A secure helper class for saving, reading, and deleting `Codable` items from the iOS Keychain.
///
/// **Role & Architectural Layer:**
/// Positioned in the **Data Layer**, `KeychainHelper` encapsulates lower-level `Security` C-APIs
/// (`SecItemAdd`, `SecItemCopyMatching`, `SecItemDelete`) into strongly-typed Swift functions.
final class KeychainHelper {
    
    /// Shared singleton instance.
    static let standard = KeychainHelper()
    
    private init() {}
    
    /// Saves an `Encodable` object into the iOS Keychain.
    ///
    /// - Parameters:
    ///   - item: The `Encodable` object to persist securely.
    ///   - service: The service key namespace (e.g., `"com.app.auth"`).
    ///   - account: The account key identifier (e.g., `"userToken"`).
    func save<T: Encodable>(_ item: T, service: String, account: String) {
        do {
            let data = try JSONEncoder().encode(item)
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: account,
                kSecValueData as String: data
            ]
            
            // Delete any existing item before saving the new payload
            SecItemDelete(query as CFDictionary)
            
            // Add the new item to Keychain
            SecItemAdd(query as CFDictionary, nil)
        } catch {
            print("❌ Keychain Save Error: \(error.localizedDescription)")
        }
    }
    
    /// Reads and decodes a `Decodable` object from the iOS Keychain.
    ///
    /// - Parameters:
    ///   - service: The service key namespace.
    ///   - account: The account key identifier.
    ///   - type: The expected `Decodable` type.
    /// - Returns: The decoded object if found and valid; otherwise `nil`.
    func read<T: Decodable>(service: String, account: String, type: T.Type) -> T? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        guard status == errSecSuccess, let data = dataTypeRef as? Data else {
            return nil
        }
        
        return try? JSONDecoder().decode(T.self, from: data)
    }
    
    /// Removes an item from the iOS Keychain.
    ///
    /// - Parameters:
    ///   - service: The service key namespace.
    ///   - account: The account key identifier.
    func delete(service: String, account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
