//
//  CommonTests.swift
//  Common
//
//  Created by Matthew Gallagher on 28/08/2025.
//

import Foundation
import Testing
@testable import Common

@Test func keychainStoreAndRetrieval() async throws {
    let key = UUID().uuidString
    let storedValue = "stored-value"

    await #expect(throws: Keychain.Error.itemNotFound) {
        try await Keychain.retrieveString(key: key)
    }

    try await Keychain.store(value: storedValue, key: key)

    let value = try await Keychain.retrieveString(key: key)
    #expect(value == storedValue)
}

@Test func keychainStoreAndDelete() async throws {
    let key = UUID().uuidString
    let storedValue = "stored-value"

    try await Keychain.store(value: storedValue, key: key)

    let value = try await Keychain.retrieveString(key: key)
    #expect(value == storedValue)

    try await Keychain.delete(key: key)

    await #expect(throws: Keychain.Error.itemNotFound) {
        try await Keychain.retrieveString(key: key)
    }
}
