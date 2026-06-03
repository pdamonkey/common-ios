//
//  Logging.swift
//  Common
//
//  Created by Matthew Gallagher on 10/11/2025.
//

import Foundation
import OSLog
import Combine

/// Provides a global and standardised logging system using OSLog.
///
/// A ``logLevel`` is set, so only logs of that level or higher are shown. This defaults to `default` but can be changed, especially useful on debug builds when more logging is useful.
///
/// Some `PassthroughSubject` values available to be subscribed to in order to detect if any `errors`, `faults` or `analytics` have been raised using the logging system.
@MainActor
public class Logging {
    /// Minimum level of logs to produce (defaults to `default`, but can be overridden).
    public static var logLevel: OSLogType = .default

    /// Allows any `errors` to be sent to any listeners.
    public static var errorRaised = PassthroughSubject<ErrorPayload, Never>()

    /// Allows any `faults` to be sent to any listeners.
    public static var faultRaised = PassthroughSubject<ErrorPayload, Never>()

    /// Allows any `events` to be sent to any listeners.
    public static var eventRaised = PassthroughSubject<EventPayload, Never>()

    /// A central place to format logging called from the static helper methods.
    /// - Parameters:
    ///   - message: The message appdto log.
    ///   - data: An array of optional ``LogData`` allowing extra private and public information to be logged.
    ///   - type: The type of log to use (defaults to `default` which is shown as `notice`).
    ///   - context: The ``LoggerContext`` containing the  coresponding logger to the correct Category (defaults to `default`).
    ///   - fileName: The filename the logging was actioned in.
    ///   - functionName: The function name the logging was actioned in.
    ///   - lineNumber: The line number the logging was actioned in.
    static func log(_ message: Any, data: [LogData] = [], type: OSLogType = .default, context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
        // Don't log anything below the current log level
        guard type.level >= Self.logLevel.level else { return }

        let file = (fileName as NSString).lastPathComponent
        let line = String(lineNumber)
        let formattedMessage = "\(type.icon) \(context.icon) \(message)"
        let method = "<\(file):\(line)~\(functionName)>"

        if data.hasPrivate {
            context.logger.log(level: type, "\(formattedMessage, privacy: .public)\(data.hasPublic ? " " : "", privacy: .public)\("\(data.public)", privacy: .public)\(data.hasPrivate ? " " : "", privacy: .public)\("\(data.private)", privacy: .private) \(method, privacy: .public)")

        } else {
            context.logger.log(level: type, "\(formattedMessage, privacy: .public)\(data.hasPublic ? " " : "", privacy: .public)\("\(data.public)", privacy: .public) \(method, privacy: .public)")
        }
    }
}

// MARK: - OSLogType
/// Extension to add an ordered log level and icon to the type.
extension OSLogType {
    /// The level order of the log type used for filtering out lower log levels.
    var level: Int {
        switch self {
        case .debug:   return 0
        case .info:    return 1
        case .default: return 2
        case .error:   return 3
        case .fault:   return 4
        default:       return -1
        }
    }

    /// An emoji icon used to identify the different types of event.
    var icon: String {
        switch self {
        case .debug:   return "🚩"
        case .info:    return "🔎"
        case .default: return "ℹ️"
        case .error:   return "⚠️"
        case .fault:   return "⛔️"
        default:       return "🐞"
        }
    }
}
