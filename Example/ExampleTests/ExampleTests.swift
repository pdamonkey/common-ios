//
//  ExampleTests.swift
//  ExampleTests
//
//  Created by Matthew Gallagher on 07/08/2025.
//

import Combine
import Common
import Testing
@testable import Example

struct ExampleTests {
    var cancellables = Set<AnyCancellable>()

    @Test mutating func testErrorPassedToListenter() async throws {
        await Logging.errorRaised.sink { errorPayload in
            #expect(errorPayload.error as? TestError == .error)
        }.store(in: &cancellables)

        await raiseError(TestError.error)
    }

    @Test mutating func testFaultPassedToListenter() async throws {
        await Logging.faultRaised.sink { errorPayload in
            #expect(errorPayload.error as? TestError == .fault)
        }.store(in: &cancellables)

        await raiseError(TestError.fault)
    }

    private enum TestError: Error {
        case error
        case fault
    }
}
