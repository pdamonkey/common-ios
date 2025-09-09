import Foundation
import os.log

// MARK: - LoggerContext
@MainActor public struct LoggerContext {
    let logger: Logger
    let icon: String

    /// Initialiser for a ``LoggerContext`` item.
    /// - Parameters:
    ///   - cateogry: The cateogry used for this context.
    ///   - icon: An icon to visually reperesent this cateogry.
    public init(category: String, icon: String) {
        self.logger = Logger(subsystem: Self.subsystem, category: category)
        self.icon = icon
    }

    /// The default ``LoggerContext`` to use if no context has been supplied.
    public static let `default` = LoggerContext(category: "app", icon: "🪵")

    /// A Keychain ``LoggerContext`` to be used for any logging provided by the Keychain feature.
    public static let keychain = LoggerContext(category: "keychain", icon: "🔐")

    /// A Network ``LoggerContext`` to be used for any logging provided by the Network feature.
    public static let network = LoggerContext(category: "network", icon: "🌐")

    /// Use the main subsystem for consistant logging.
    public private(set) static var subsystem = Bundle.main.bundleIdentifier ?? "none"
}

// MARK: - Static log methods

/// Log a `debug` message.
/// - Parameters:
///   - message: The message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - logger: The Logger type coresponding to the correct Category (defaults to `.app`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func debug(_ message: String, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(message, data: data, type: .debug, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
}

/// Log an `info` message.
/// - Parameters:
///   - message: The message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - logger: The Logger type coresponding to the correct Category (defaults to `.app`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func info(_ message: String, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(message, data: data, type: .info, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
}

/// Log a `notice` message.
/// - Parameters:
///   - message: The message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - logger: The Logger type coresponding to the correct Category (defaults to `.app`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor
public func notice(_ message: String, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(message, data: data, type: .default, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
}

/// Log an `error` message.
/// - Parameters:
///   - error: The error to log.
///   - message: The optional message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - logger: The Logger type coresponding to the correct Category (defaults to `.app`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func raiseError(_ error: Error, message: String? = nil, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(formattedErrorMessage(error: error, message: message), data: data, type: .error, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    Logging.errorRaised.send(ErrorPayload(error: error, message: message, data: data))
}

/// Log a `fault` message.
/// - Parameters:
///   - error: The error to log.
///   - message: The optional message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - logger: The Logger type coresponding to the correct Category (defaults to `.app`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func fault(_ error: Error, message: String? = nil, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(formattedErrorMessage(error: error, message: message), data: data, type: .fault, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    Logging.faultRaised.send(ErrorPayload(error: error, message: message, data: data))
}

/// Log a message.
/// - Parameters:
///   - message: The message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - type: The type of log to use (defaults to `.default`).
///   - logger: The Logger type coresponding to the correct Category (defaults to `.app`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func log(_ message: String, data: LogData..., type: OSLogType = .default, context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(message, data: data, type: type, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
}

/// Log a navigation analytics event.
/// - Parameters:
///   - screen: The screen that has been displayed.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - logger: The Logger type coresponding to the correct Category (defaults to `.app`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func navigation(screen: EventType.Screen, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log("\(EventType.navigation(screen).icon) [\(screen.name)] shown", data: data, type: .default, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    Logging.eventRaised.send(EventPayload(type: EventType.navigation(screen), data: data))
}

/// Log an action analytics event.
/// - Parameters:
///   - screen: The ``Screen`` the action is performed on.
///   - action: The ``Action`` used for the action event.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - logger: The Logger type coresponding to the correct Category (defaults to `.app`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func action(screen: EventType.Screen, item: EventType.Item, action: EventType.Action = .tap, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    let analyticsData = data.map { LogData(key: $0.key, value: $0.value, isPublic: true) }
    Logging.log("\(EventType.action(screen, item, action).icon) [\(screen.name)] \(item.name) \(action.name)", data: analyticsData, type: .default, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    Logging.eventRaised.send(EventPayload(type: EventType.action(screen, item, action), data: data))
}

/// Log an analytics event.
/// - Parameters:
///   - screen: The ``Screen`` the action is performed on.
///   - event: The ``Event`` actioned.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - logger: The Logger type coresponding to the correct Category (defaults to `.app`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func event(screen: EventType.Screen? = nil, event: EventType.Event, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    let analyticsData = data.map { LogData(key: $0.key, value: $0.value, isPublic: true) }
    Logging.log("\(EventType.event(screen, event).icon)\(screen != nil ? "[\(screen!.name)]" : "") \(event.name)\(event.value != nil ? " (\(event.value!))" : "")", data: analyticsData, type: .default, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    Logging.eventRaised.send(EventPayload(type: EventType.event(screen, event), data: data))
}

/// Format error text including optional message string.
/// - Parameters:
///   - error: The error being formatted.
///   - message: The optional message to add to the error description.
/// - Returns: A string repressenting the `Error`, using `LocalizedError` if available.
private func formattedErrorMessage(error: Error, message: String?) -> String {
    var errorDescription = "\(error)"

    if let localizedError = error as? LocalizedError, let description = localizedError.errorDescription {
        errorDescription = description
    }

    if let message {
        return "\(message) \(errorDescription)"
    } else {
        return errorDescription
    }
}

/// Used to determine what type of event is being raised.
public enum EventType {
    case action(Screen, Item, Action)
    case event(Screen?, Event)
    case navigation(Screen)

    /// An emoji icon used to identify the different types of event.
    var icon: String {
        switch self {
        case .action: "🎯"
        case .event: "⚡️"
        case .navigation: "🧭"
        }
    }

    /// A screen used for handling screen based analytics.
    public struct Screen: Equatable {
        public let name: String

        /// Initialise a new ``Screen`` type
        ///
        /// - Parameters:
        ///   - name: The name for this screen.
        public init(name: String) {
            self.name = name
        }
    }

    /// An item an action has been performed on.
    public struct Item: Equatable {
        public let name: String

        /// Initialise a new ``Item`` type
        ///
        /// - Parameters:
        ///   - name: The name for the item.
        public init(name: String) {
            self.name = name
        }
    }

    /// An action used for handling screen based action analytics.
    @MainActor public struct Action: Equatable {
        public let name: String

        /// Initialise a new ``Action`` type
        ///
        /// - Parameters:
        ///   - name: The name for this action.
        public init(name: String) {
            self.name = name
        }

        /// The `rowSelected` action is used when selecting rows in a `Table` or `List`.
        public static let rowSelected = Action(name: "row_selected")

        /// The `tap` action is used when tapping on a `Button` or other screen element.
        public static let tap = Action(name: "tapped")

        /// The `valueChanged` action is used when a value of an item has changed, such as a `SegmentedControl`.
        public static let valueChanged = Action(name: "value_changed")
    }

    /// An Event that has been performed.
    public struct Event: Equatable {
        public let name: String
        public let value: String?

        /// Initialise a new ``Event`` type.
        /// - Parameters:
        ///   - name: The name for the event.
        ///   - value: An optional value for the event.
        public init(name: String, value: String? = nil) {
            self.name = name
            self.value = value
        }
    }
}

/// Playload used when raising an `Event`.
public struct EventPayload {
    public let type: EventType
    public let data: [LogData]

    /// Converts the array of ``LogData`` elements into a dictionary, adding a default `Key` if required.
    public var additionalParameters: [String: Any] {
        var keyIndex = 0
        let userInfo: [String: Any] = data.reduce(into: [:]) { result, data in
            result[data.key ?? "key\(keyIndex)"] = data.value
            keyIndex += 1
        }

        return userInfo
    }
}

/// Playload used when raising an `Error` or `Fault`.
public struct ErrorPayload {
    public let error: Error
    public let message: String?
    public let data: [LogData]

    /// Converts the array of ``LogData`` elements into a dictionary, adding a default `Key` if required.
    public var userInfo: [String: String] {
        var keyIndex = 0
        var userInfo: [String: String] = data.public.reduce(into: [:]) { result, data in
            result[data.key ?? "key\(keyIndex)"] = "\(data.value)"
            keyIndex += 1
        }

        if let localizedError = error as? LocalizedError {
            userInfo["localisedDescription"] = localizedError.localizedDescription
        } else {
            userInfo["errorCase"] = String(describing: error)
        }

        userInfo["message"] = message

        return userInfo
    }
}
