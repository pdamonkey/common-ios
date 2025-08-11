//
//  ExampleUITests.swift
//  ExampleUITests
//
//  Created by Matthew Gallagher on 07/08/2025.
//

import XCTest

final class ExampleUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testExample() throws {
        let app = XCUIApplication()
        app.launch()
    }
}
