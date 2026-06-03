//
//  Keychain.swift
//  Common
//
//  Created by Matthew Gallagher on 28/08/2025.
//

import Foundation
import Security

/// A Swift Keychain wrapper.
///
/// Allows setting, retrieving and deleting secure items associated with a key.
public final class Keychain {
    /// Isolated background queue.
    private static let queue = DispatchQueue(label: "com.pdamonkey.common.keychain", qos: .userInitiated)

    /// Retrieve a `String` value for a key from the Keychain.
    /// - Parameter key: The key representing the stored string.
    /// - Returns: The `String` value associated with the key.
    /// - Throws: ``Keychain/Error``
    public static func retrieveString(key: String) async throws -> String {
        let valueData: Data = try await retrieve(key: key)

        guard let value = String(data: valueData, encoding: .utf8) else {
            throw Error.unableToConvertToString
        }

        return value
    }

    /// Retrieve an `Int` value for a key from the Keychain.
    /// - Parameter key: The key representing the stored string.
    /// - Returns: The `Int` value associated with the key.
    /// - Throws: ``Keychain/Error``
    public static func retrieveInt(key: String) async throws -> Int {
        let valueData: Data = try await retrieve(key: key)

        guard let value = String(data: valueData, encoding: .utf8) else {
            throw Error.unableToConvertToString
        }

        if let intValue = Int(value) {
            return intValue
        }

        throw Error.unableToConvertToInt
    }

    /// Retrieve a `Decodable` item for a key from the Keychain.
    /// - Parameter key: The key representing the stored item.
    /// - Returns: The decoded item associated with the key.
    /// - Throws: ``Keychain/Error``
    public static func retrieve<Item: Decodable>(key: String) async throws -> Item {
        let data: Data = try await retrieve(key: key)

        guard let item = try? JSONDecoder().decode(Item.self, from: data) else {
            throw Error.unableToDecode
        }

        return item
    }

    /// Retrieve a `Data` value for a key from the Keychain.
    /// - Parameter key: The key representing the stored data.
    /// - Returns: The `Data` value associated with the key.
    public static func retrieve(key: String) async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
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
                        continuation.resume(throwing: Error.unableToConvertToString)
                        return
                    }

                    Task { await debug("Secure value retreived", data: key.log("key"), context: .keychain) }
                    continuation.resume(returning: valueData)
                case errSecItemNotFound:
                    continuation.resume(throwing: Error.itemNotFound)
                default:
                    continuation.resume(throwing: Error.servicesError(status: status))
                }
            }
        }
    }

    /// Store a `String` value for a key in the Keychain.
    /// - Parameters:
    ///   - value: The `String` value to store.
    ///   - key: The key representing the stored string.
    public static func store(value: String, key: String) async throws {
        guard let data = value.data(using: .utf8) else { throw Error.badData }
        try await store(value: data, key: key)
    }

    /// Store an `Int` value for a key in the Keychain.
    /// - Parameters:
    ///   - value: The `Int` value to store.
    ///   - key: The key representing the stored string.
    public static func store(value: Int, key: String) async throws {
        guard let data = "\(value)".data(using: .utf8) else { throw Error.badData }
        try await store(value: data, key: key)
    }

    /// Store an `Encodable` item for a key into the Keychain.
    /// - Parameters:
    ///   - item: An item to store which conforms to the `Encodable` protocol.
    ///   - key: The key representing the stored item.
    public static func store<Item: Encodable>(item: Item, key: String) async throws {
        let data = try JSONEncoder().encode(item)
        try await store(value: data, key: key)
    }

    /// Store a `Data` value for a key into the Keychain.
    /// - Parameters:
    ///   - value: The `Data` value to store.
    ///   - key: The key representing the stored data.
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

    /// Update a `String` value for a key in the Keychain.
    /// - Parameters:
    ///   - value: The `String` value to store.
    ///   - key: The key representing the stored string.
    public static func update(value: String, key: String) async throws {
        guard let data = value.data(using: .utf8) else { throw Error.badData }
        try await update(value: data, key: key)
    }

    /// Update a `Data` value for a key in the Keychain.
    /// - Parameters:
    ///   - value: The `Data` value to store.
    ///   - key: The key to represent the stored data.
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
    /// - Parameter key: The key representing the stored item.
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

    /// Retrieve the current bundle identifier to be used as the Keychain account.
    private static let account: String = {
        Bundle.main.bundleIdentifier ?? "none"
    }()

    // MARK: - Error
    /// A localised error enum for throwing errors within the ``Keychain`` methods.
    ///
    /// ## Topics
    ///
    /// ### Errors
    ///
    /// - ``badData``
    /// - ``itemNotFound``
    /// - ``unableToConvertToString``
    /// - ``unableToDecode``
    /// - ``servicesError(status:)``
    public enum Error: LocalizedError, Equatable {
        /// Bad data was encountered while converting the value into data.
        case badData
        /// The expected item was not found.
        case itemNotFound
        /// Unable to convert the value to an `Int`.
        case unableToConvertToInt
        /// Unable to convert the value to a `String`.
        case unableToConvertToString
        /// Unable to decode the stored value.
        case unableToDecode
        /// A Keychain services error was received.
        case servicesError(status: OSStatus)

        public var errorDescription: String? {
            switch self {
            case .badData: return "Bad data"
            case .itemNotFound: return "Item not found"
            case .unableToConvertToInt: return "Unable to convert to Int"
            case .unableToConvertToString: return "Unable to convert to string"
            case .unableToDecode: return "Unable to decode the item"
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

