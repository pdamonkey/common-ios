//
//  Keychain.swift
//  Common
//
//  Created by Matthew Gallagher on 28/08/2025.
//

import Foundation
import Security

public final class Keychain {
    /// Retrieve a String value for a key inside the Keychain.
    ///
    /// - Parameter key: The key to retrieve the value from.
    /// - Returns: the ``String`` value associated with the key.
    public static func retrieveString(key: String) async throws -> String {
        let valueData: Data = try await retrieve(key: key)

        guard let value = String(data: valueData, encoding: .utf8) else {
            throw Error.unableToConvertToString
        }

        return value
    }

    /// Retrieve a Data value for a key inside the Keychain.
    ///
    /// - Parameter key: The key to retrieve the value from.
    /// - Returns: the ``Data`` value associated with the key.
    public static func retrieve(key: String) async throws -> Data {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: key,
            kSecMatchLimit as String: kSecMatchLimitOne,
            kSecReturnAttributes as String: true,
            kSecReturnData as String: true
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        switch status {
        case errSecSuccess:
            guard
                let existingItem = item as? [String: Any],
                let valueData = existingItem[kSecValueData as String] as? Data
            else {
                throw Error.unableToConvertToString
            }

            await debug("Secure value retreived", data: key.log("key"), context: .keychain)
            return valueData
        case errSecItemNotFound:
            throw Error.itemNotFound
        default:
            throw Error.servicesError(status: status)
        }
    }

    /// Store a String value for a key into the Keychain.
    ///
    /// - Parameters:
    ///   - value: the ``String`` value to store.
    ///   - key: The key to store the value under.
    public static func store(value: String, key: String) async throws {
        guard let data = value.data(using: .utf8) else { throw Error.badData }
        try await store(value: data, key: key)
    }

    /// Store a Data value for a key into the Keychain.
    ///
    /// - Parameters:
    ///   - value: the ``Data`` value to store.
    ///   - key: The key to store the value under.
    public static func store(value: Data, key: String) async throws {
        guard value.isEmpty == false else {
            try await delete(key: key); return
        }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: key,
            kSecValueData as String: value
        ]

        let status = SecItemAdd(query as CFDictionary, nil)

        switch status {
        case errSecSuccess:
            await debug("Secure value stored", data: key.log("key"), context: .keychain)
        case errSecDuplicateItem:
            try await update(value: value, key: key)
        default:
            throw Error.servicesError(status: status)
        }
    }

    /// Update a String value for a key inside the Keychain.
    ///
    /// - Parameters:
    ///   - value: the ``String`` value to store.
    ///   - key: The key to store the value under.
    public static func update(value: String, key: String) async throws {
        guard let data = value.data(using: .utf8) else { throw Error.badData }
        try await update(value: data, key: key)
    }

    /// Update a Data value for a key inside the Keychain.
    ///
    /// - Parameters:
    ///   - value: the ``Data`` value to store.
    ///   - key: The key to store the value under.
    public static func update(value: Data, key: String) async throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: key
        ]

        let attributes: [String: Any] = [
            kSecValueData as String: value
        ]

        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)

        switch status {
        case errSecSuccess:
            await debug("Secure value updated", data: key.log("key"), context: .keychain)
        case errSecItemNotFound:
            throw Error.itemNotFound
        default:
            throw Error.servicesError(status: status)
        }
    }

    /// Delete a value for a key from the Keychain.
    ///
    /// - Parameter key: The key to store the value under.
    public static func delete(key: String) async throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: key
        ]

        let status = SecItemDelete(query as CFDictionary)

        switch status {
        case errSecSuccess:
            await debug("Secure value deleted", data: key.log("key"), context: .keychain)
        case errSecItemNotFound:
            throw Error.itemNotFound
        default:
            throw Error.servicesError(status: status)
        }
    }

    /// Retrieve the current bundle identifier to be used as the Keychain account..
    private static let account: String = {
        Bundle.main.bundleIdentifier ?? "none"
    }()

    // MARK: - Error
    public enum Error: LocalizedError, Equatable {
        case badData
        case itemNotFound
        case unableToConvertToString
        case servicesError(status: OSStatus)

        public var errorDescription: String? {
            switch self {
            case .badData: return "Bad data"
            case .itemNotFound: return "Item not found"
            case .unableToConvertToString: return "Unable to convert to string"
            case .servicesError(status: let status):
                if let errorMessage = SecCopyErrorMessageString(status, nil) {
                    return String(errorMessage)
                } else {
                    return "Service Error [code: \(status)]"
                }
            }
        }
    }
}
