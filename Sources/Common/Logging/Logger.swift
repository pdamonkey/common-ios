//
//  Logger.swift
//  Common
//
//  Created by Matthew Gallagher on 10/11/2025.
//

import Foundation
import os.log

/// Log a `debug` message.
///
/// Example:
/// ```swift
/// debug("Something has happened", context: .app)
/// ```
///
/// - Parameters:
///   - message: The message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - context: The ``LoggerContext`` type coresponding to the logging context (defaults to `default`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func debug(_ message: String, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(message, data: data, type: .debug, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
}

/// Log an `info` message.
///
/// Example:
/// ```swift
/// info("Something has happened", context: .app)
/// ```
///
/// - Parameters:
///   - message: The message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - context: The ``LoggerContext`` type coresponding to the logging context (defaults to `default`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func info(_ message: String, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(message, data: data, type: .info, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
}

/// Log a `notice` message.
///
/// Example:
/// ```swift
/// notice("Something has happened", context: .app)
/// ```
///
/// - Parameters:
///   - message: The message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - context: The ``LoggerContext`` type coresponding to the logging context (defaults to `default`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor
public func notice(_ message: String, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(message, data: data, type: .default, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
}

/// Log an `error` message.
///
/// Example:
/// ```swift
/// raiseError(error, context: .app)
/// ```
///
/// - Parameters:
///   - error: The error to log.
///   - message: The optional message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - context: The ``LoggerContext`` type coresponding to the logging context (defaults to `default`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func raiseError(_ error: Error, message: String? = nil, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(formattedErrorMessage(error: error, message: message), data: data, type: .error, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    Logging.errorRaised.send(ErrorPayload(error: error, message: message, data: data))
}

/// Log a `fault` message.
///
/// Example:
/// ```swift
/// raiseFault(error, context: .app)
/// ```
///
/// - Parameters:
///   - error: The error to log.
///   - message: The optional message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - context: The ``LoggerContext`` type coresponding to the logging context (defaults to `default`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func fault(_ error: Error, message: String? = nil, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(formattedErrorMessage(error: error, message: message), data: data, type: .fault, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    Logging.faultRaised.send(ErrorPayload(error: error, message: message, data: data))
}

/// Log a message.
///
/// Example:
/// ```swift
/// log("The user has logged in", data: username.log("username"), type: .info, context: .app)
/// ```
///
/// - Parameters:
///   - message: The message to log.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - type: The type of log to use (defaults to `default`).
///   - context: The ``LoggerContext`` type coresponding to the logging context (defaults to `default`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func log(_ message: String, data: LogData..., type: OSLogType = .default, context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log(message, data: data, type: type, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
}

/// Log a navigation analytics **navigation** event.
///
/// Example:
/// ```swift
/// let screen = EventType.Screen(name: "screen")
/// navigation(screen: screen, context: .app)
/// ```
///
/// - Parameters:
///   - screen: The ``EventType/Screen`` that has been displayed.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - context: The ``LoggerContext`` type coresponding to the logging context (defaults to `default`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func navigation(screen: EventType.Screen, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    Logging.log("\(EventType.navigation(screen).icon) [\(screen.name)] shown", data: data, type: .default, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    Logging.eventRaised.send(EventPayload(type: EventType.navigation(screen), data: data))
}

/// Log an action analytics **action** event.
///
/// Example:
/// ```swift
/// let screen = EventType.Screen(name: "screen")
/// let item = EventType.Item(name: "button")
/// action(screen: screen, item: item, action: .tap, context: .app)
/// ```
///
/// - Parameters:
///   - screen: The ``EventType/Screen`` the action is performed on.
///   - action: The ``EventType/Action`` used for the action event.
///   - item: The ``EventType/Item`` the action is performed on.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - context: The ``LoggerContext`` type coresponding to the logging context (defaults to `default`).
///   - fileName: The filename the logging was actioned in.
///   - functionName: The function name the logging was actioned in.
///   - lineNumber: The line number the logging was actioned in.
@MainActor public func action(screen: EventType.Screen, item: EventType.Item, action: EventType.Action = .tap, data: LogData..., context: LoggerContext = .default, fileName: String = #file, functionName: String = #function, lineNumber: Int = #line) {
    let analyticsData = data.map { LogData(key: $0.key, value: $0.value, isPublic: true) }
    Logging.log("\(EventType.action(screen, item, action).icon) [\(screen.name)] \(item.name) \(action.name)", data: analyticsData, type: .default, context: context, fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    Logging.eventRaised.send(EventPayload(type: EventType.action(screen, item, action), data: data))
}

/// Log an analytics event.
///
/// Example:
/// ```swift
/// let screen = EventType.Screen(name: "screen")
/// let onboardingComplete = EventType.Event(name: "onboarding_complete")
/// event(screen: screen, event: onboardingComplete, context: .app)
/// ```
///
/// - Parameters:
///   - screen: The ``EventType/Screen`` the action is performed on.
///   - event: The ``EventType/Event`` actioned.
///   - data: A variadic property of ``LogData`` allowing extra private and public information to be logged.
///   - context: The ``LoggerContext`` type coresponding to the logging context (defaults to `default`).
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

/// An event type which is used to determine what type of event is being raised.
///
/// ## Topics
///
/// ### Event Types
///
/// ``action(_:_:_:)``
/// ``event(_:_:)``
/// ``navigation(_:)``
public enum EventType {
    /// Used to log when an action has been performed, including the screen, item and action type.
    case action(Screen, Item, Action)
    /// Used to log when a custom event has been performed, including the optional screen if appropriate.
    case event(Screen?, Event)
    /// Used to log when a navigation has been performed, including the screen.
    case navigation(Screen)

    /// An emoji icon used to identify the event type.
    var icon: String {
        switch self {
        case .action: "🎯"
        case .event: "⚡️"
        case .navigation: "🧭"
        }
    }

    /// A screen used to describe the screen used for the analytics event.
    public struct Screen: Equatable {
        /// The name of the screen.
        public let name: String

        /// Initialize a new ``Screen`` type
        ///
        /// Initialization example:
        /// ```swift
        /// let welcomeScreen = Screen(name: "welcome")
        /// ```
        ///
        /// - Parameters:
        ///   - name: The name for this screen.
        public init(name: String) {
            self.name = name
        }
    }

    /// An item used to describe the item an action was performed on.
    public struct Item: Equatable {
        /// The name of the item.
        public let name: String

        /// Initialize a new ``Item`` type
        ///
        /// Initialization example:
        /// ```swift
        /// let buttonItem = Item(name: "button")
        /// ```
        ///
        /// - Parameters:
        ///   - name: The name for the item.
        public init(name: String) {
            self.name = name
        }
    }

    /// An action used to describe what type of action was performed on the analytics event.
    @MainActor public struct Action: Equatable {
        /// The name of the action.
        public let name: String

        /// Initialize a new ``Action`` type
        ///
        /// Initialization example:
        /// ```swift
        /// let tapAction = Action(name: "tapped")
        /// ```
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

    /// An customer analytcs event that has been performed.
    public struct Event: Equatable {
        /// The name of the custom event.
        public let name: String
        /// An optional value that cna be stored against the custom event.
        public let value: String?

        /// Initialize a new ``Event`` type.
        ///
        /// Initialization example:
        /// ```swift
        /// let onboardingEvent = Event(name: "onboarding_completed")
        /// ```
        ///
        /// - Parameters:
        ///   - name: The name for the event.
        ///   - value: An optional value for the event.
        public init(name: String, value: String? = nil) {
            self.name = name
            self.value = value
        }
    }
}

/// Playload used when raising an ``EventType``.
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
