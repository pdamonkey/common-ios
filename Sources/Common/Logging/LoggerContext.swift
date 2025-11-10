//
//  LoggerContext.swift
//  Common
//
//  Created by Matthew Gallagher on 10/11/2025.
//

import Foundation
import os.log

/// The logger context, to be used to split the logs into specific usage areas.
///
/// It is recommended to add new ``LoggerContext`` items and use them to help filtering of logs easier. This will be done throughout the SDK for any SingleId code.
///
/// The ones included in the standard implemtation are as follows:
/// - `default`: The default logging context to be use if no other context is provided.
/// - `keychain`: The logging context to use for anything releated to the ``Keychain`` wrapper.
/// - `network`: The logging context to use for anything related to the ``Network`` layer.
@MainActor public struct LoggerContext {
    let logger: Logger
    let icon: String

    /// Initializer for a ``LoggerContext`` item.
    /// - Parameters:
    ///   - category: The cateogry used for this context.
    ///   - icon: An icon to visually reperesent this context.
    public init(category: String, icon: String) {
        self.logger = Logger(subsystem: Self.subsystem, category: category)
        self.icon = icon
    }

    /// The default ``LoggerContext`` to use if no context has been supplied.
    public static let `default` = LoggerContext(category: "app", icon: "🪵")

    /// A Keychain ``LoggerContext`` to be used for any logging provided by the Keychain wrapper.
    public static let keychain = LoggerContext(category: "keychain", icon: "🔐")

    /// A Network ``LoggerContext`` to be used for any logging provided by the Network layer.
    public static let network = LoggerContext(category: "network", icon: "🌐")

    /// Use the main subsystem for consistant logging.
    public private(set) static var subsystem = Bundle.main.bundleIdentifier ?? "none"
}
