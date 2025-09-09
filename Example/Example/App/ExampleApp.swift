//
//  ExampleApp.swift
//  Example
//
//  Created by Matthew Gallagher on 07/08/2025.
//

import Common
import SwiftUI

@main
struct ExampleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    Logging.logLevel = .debug
                }
        }
    }
}

// MARK: - LoggerContext
extension LoggerContext {
    /// The App ``LoggerContext`` to use for any code related to the Example App.
    public static let app = LoggerContext(category: "app", icon: "📱")
}
