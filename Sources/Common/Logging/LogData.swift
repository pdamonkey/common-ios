import Foundation

/// A structure to store data to be passed into the logging system.
public struct LogData: CustomStringConvertible {
    let key: String?
    let value: Any
    let isPublic: Bool

    /// Initialiser of an item of ``LogData``.
    /// - Parameters:
    ///   - key: An optional key assigned to the value.
    ///   - value: The value to be logged.
    ///   - isPublic: Whether the value will be publically visible in the debug logs (always visible if debugging through Xcode).
    public init(key: String? = nil, value: Any, isPublic: Bool = false) {
        self.key = key
        self.value = value
        self.isPublic = isPublic
    }

    /// The description desplayed within the log.
    public var description: String {
        "\(isPublic == false ? "🔐" : "")\(key != nil ? "\(key!):" : "")\(value)"
    }
}

// MARK: - Array helper methods
public extension Array where Element == LogData {
    /// An array of all `Private` ``LogData`` elements.
    var `private`: [LogData] {
        filter { $0.isPublic == false }
    }

    /// An array of all `Public` ``LogData`` elements.
    var `public`: [LogData] {
        filter { $0.isPublic }
    }

    /// Indicates whether the ``LogData`` element is `Private`.
    var hasPrivate: Bool {
        `private`.isEmpty == false
    }

    /// Indicates whether the ``LogData`` element is `Public`.
    var hasPublic: Bool {
        `public`.isEmpty == false
    }
}

// MARK: - StringInterpolation
extension String.StringInterpolation {
    /// Converts an array of ``LogData`` elements into a readable string format.
    /// - Parameter value: An array of ``LogData`` values to convert.
    mutating func appendInterpolation(_ value: [LogData]) {
        // Don't display for empty value
        guard value.isEmpty == false else { return }

        appendLiteral("[")
        appendLiteral(value.map { "\($0)" }.joined(separator: ", "))
        appendLiteral("]")
    }

    /// Converts a ``LogData`` element into a readable string format.
    /// - Parameter value: The ``LogData`` value to convert.
    mutating func appendInterpolation(_ value: LogData) {
        if let key = value.key {
            appendLiteral("\(value.isPublic ? "" : "🔐 ")\(key):\(value.value)")
        } else {
            appendLiteral("\(value.isPublic ? "" : "🔐 ")\(value.value)")
        }
    }
}

// MARK: - String extension
public extension String {
    /// Converts a `String` into a ``LogData`` item.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `String` value.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        LogData(key: key, value: self, isPublic: isPublic)
    }
}

// MARK: - Optional String extension
public extension String? {
    /// Converts an optional `String` into a ``LogData`` item.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `String` value, converting a null value to `(empty)`.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        LogData(key: key, value: self ?? "(empty)", isPublic: isPublic)
    }
}

// MARK: - Numeric extension
public extension Numeric {
    /// Converts a `Numeric` value into a ``LogData`` item.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `Numeric` value.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        LogData(key: key, value: self, isPublic: isPublic)
    }
}

// MARK: - Bool extension
public extension Bool {
    /// Converts a `Bool` value into a ``LogData`` item.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `Bool` value.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        LogData(key: key, value: self, isPublic: isPublic)
    }
}

// MARK: - URL extension
public extension URL {
    /// Converts a `URL` into a ``LogData`` item.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `URL` value.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        LogData(key: key, value: absoluteString, isPublic: isPublic)
    }
}

public extension URL? {
    /// Converts an optional `URL` into a ``LogData`` item.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `URL` value, converting a null value to `(empty)`.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        guard let url = self else {
            return LogData(key: key, value: "nil", isPublic: isPublic)
        }

        return url.log(key, isPublic: isPublic)
    }
}

// MARK: - Encodable extension
public extension Encodable {
    /// Converts an `Encodable` type into a ``LogData`` item.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `Encodable` type.
    func logEncodable(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted

        if let data = try? encoder.encode(self), let string = String(data: data, encoding: .utf8) {
            return string.log(key, isPublic: isPublic)
        } else {
            return "<could not encode item>".log(key, isPublic: isPublic)
        }
    }
}

// MARK: - LogData extension for [String: Any] dicitonary
public extension [String: Any] {
    /// Converts a `[String: Any]` dictionary into a ``LogData`` item containing a `String` represenation of the dictionary as its value.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `URL` value.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        LogData(key: key, value: sortedString, isPublic: isPublic)
    }

    /// Converts the dictionary into a string representation.
    private var sortedString: String {
        let array = keys.sorted().map {
            "\($0): \(self[$0] ?? "nil")"
        }

        return "{\(array.joined(separator: ", "))}"
    }
}

public extension [String: Any]? {
    /// Converts an optional `[String: Any]` dictionary into a ``LogData`` item containing a `String` represenation of the dictionary as its value.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `String` value, converting a null value to `[:]`.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        guard let dict = self else {
            return LogData(key: key, value: "[:]", isPublic: isPublic)
        }

        return dict.log(key, isPublic: isPublic)
    }
}

// MARK: - LogData extension for [AnyHashable: Any] dicitonary
public extension [AnyHashable: Any] {
    /// Converts a `[AnyHashable: Any]` dictionary into a ``LogData`` item containing a `String` represenation of the dictionary as its value.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `String` value.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        LogData(key: key, value: String(describing: self), isPublic: isPublic)
    }
}

public extension [AnyHashable: Any]? {
    /// Converts an optional `[AnyHashable: Any]` dictionary into a ``LogData`` item containing a `String` represenation of the dictionary as its value.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `String` value, converting a null value to `[:]`.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        guard let dict = self else {
            return LogData(key: key, value: "[:]", isPublic: isPublic)
        }

        return dict.log(key, isPublic: isPublic)
    }
}

// MARK: - Error extension
public extension Error {
    /// Converts an `Error` into a ``LogData`` item.
    /// - Parameters:
    ///   - key: The key to display alongside the string, defaults to `nil`.
    ///   - isPublic: Whether the data item is public or not, defaults to `false`.
    /// - Returns: The ``LogData`` item from the `Error` value.
    func log(_ key: String? = nil, isPublic: Bool = false) -> LogData {
        LogData(key: key, value: localizedDescription, isPublic: isPublic)
    }
}

// MARK: - LoggableData Protocol
public protocol LoggableData {
    func log(_ key: String?, isPublic: Bool) -> LogData
}
