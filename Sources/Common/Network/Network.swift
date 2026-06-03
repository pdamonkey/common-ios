//
//  Network.swift
//  Common
//
//  Created by Matthew Gallagher on 10/11/2025.
//

import Foundation

/// A Network layer to help facilitate communication with REST endpoints.
public class Network {
    /// Send a `DELETE` request.
    ///
    /// An example of using the **delete** method:
    /// ```swift
    /// let url = URL(string: "https://postman-echo.com/delete")!
    /// let response = try await Network.delete(url: url)
    /// ```
    ///
    /// - Parameters:
    ///   - url: The URL of the request.
    ///   - headers: An optional dictionary of headers required for the request.
    ///   - responseType: The type of decodable repsonse, required if not already identified by the return type.
    ///   - decoder: An optional decoder to replace the default `JSONDecoder`.
    ///   - keyDecodingStrategy: A custom `KeyDecodingStrategy` to replace the default value `useDefaultKeys`.
    ///   - dateDecodingStratergy: A custom `DateDecodingStrategy` to replace the default value `deferredToDate`.
    /// - Returns: A `Decodable` item.
    /// - Throws: ``Network/Error``
    public static func delete<T: Decodable>(url: URL, headers: [String: String]? = nil, responseType: T.Type = T.self, decoder: JSONDecoder? = nil,
                                            keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate,
                                            fileName: String = #file, functionName: String = #function, lineNumber: Int = #line)
    async throws -> T {
        try await performRequest(url: url, headers: headers, method: .delete, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy,
                                 fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    }

    /// Sends a `GET` request.
    ///
    /// An example of using the **get** method:
    /// ```swift
    /// let url = URL(string: "https://postman-echo.com/get")!
    /// let response = try await Network.get(url: url)
    /// ```
    ///
    /// - Parameters:
    ///   - url: The URL of the request.
    ///   - headers: An optional dictionary of headers required for the request.
    ///   - responseType: The type of decodable repsonse, required if not already identified by the return type.
    ///   - decoder: An optional decoder to replace the default `JSONDecoder`.
    ///   - keyDecodingStrategy: A custom `KeyDecodingStrategy` to replace the default value `useDefaultKeys`.
    ///   - dateDecodingStratergy: A custom `DateDecodingStrategy` to replace the default value `deferredToDate`.
    /// - Returns: A `Decodable` item.
    /// - Throws: ``Network/Error``
    public static func get<T: Decodable>(url: URL, headers: [String: String]? = nil, responseType: T.Type = T.self, decoder: JSONDecoder? = nil,
                                         keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate,
                                         fileName: String = #file, functionName: String = #function, lineNumber: Int = #line)
    async throws -> T {
        try await performRequest(url: url, headers: headers, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy, fileName: fileName,
                                 functionName: functionName, lineNumber: lineNumber)
    }

    /// Sends a `POST` request.
    ///
    /// An example of using the **post** method:
    /// ```swift
    /// let url = URL(string: "https://postman-echo.com/post")!
    /// let body = Body(body: "my body")
    /// let response = try await Network.post(url: url, body: body)
    /// ```
    ///
    /// - Parameters:
    ///   - url: The URL of the request.
    ///   - headers: An optional dictionary of headers required for the request.
    ///   - body: An optional encodable body element if required by the request.
    ///   - responseType: The type of decodable repsonse, required if not already identified by the return type.
    ///   - decoder: An optional decoder to replace the default `JSONDecoder`.
    ///   - keyDecodingStrategy: A custom `KeyDecodingStrategy` to replace the default value `useDefaultKeys`.
    ///   - dateDecodingStratergy: A custom `DateDecodingStrategy` to replace the default value `deferredToDate`.
    /// - Returns: A `Decodable` item.
    /// - Throws: ``Network/Error``
    public static func post<T: Decodable, Body: Encodable>(url: URL, headers: [String: String]? = nil, body: Body? = nil, responseType: T.Type = T.self, decoder: JSONDecoder? = nil,
                                          keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate,
                                          fileName: String = #file, functionName: String = #function, lineNumber: Int = #line)
    async throws -> T {
        let encodedBody = try JSONEncoder().encode(body)
        return try await performRequest(url: url, headers: headers, body: encodedBody, method: .post, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy,
                                 fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    }

    /// Sends a `POST` request.
    ///
    /// An example of using the **post** method:
    /// ```swift
    /// let url = URL(string: "https://postman-echo.com/post")!
    /// let body = #"{"body": "my body"}"#.data(using: .utf8)!
    /// let response = try await Network.post(url: url, body: body)
    /// ```
    ///
    /// - Parameters:
    ///   - url: The URL of the request.
    ///   - headers: An optional dictionary of headers required for the request.
    ///   - body: An optional body if required by the request.
    ///   - responseType: The type of decodable repsonse, required if not already identified by the return type.
    ///   - decoder: An optional decoder to replace the default `JSONDecoder`.
    ///   - keyDecodingStrategy: A custom `KeyDecodingStrategy` to replace the default value `useDefaultKeys`.
    ///   - dateDecodingStratergy: A custom `DateDecodingStrategy` to replace the default value `deferredToDate`.
    /// - Returns: A `Decodable` item.
    /// - Throws: ``Network/Error``
    public static func post<T: Decodable>(url: URL, headers: [String: String]? = nil, body: Data, responseType: T.Type = T.self, decoder: JSONDecoder? = nil,
                                          keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate,
                                          fileName: String = #file, functionName: String = #function, lineNumber: Int = #line)
    async throws -> T {
        try await performRequest(url: url, headers: headers, body: body, method: .post, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy,
                                 fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    }

    /// Send a `PUT` request.
    ///
    /// An example of using the **put** method:
    /// ```swift
    /// let url = URL(string: "https://postman-echo.com/put")!
    /// let body = #"{"body": "my body"}"#.data(using: .utf8)!
    /// let response = try await Network.put(url: url, body: body)
    /// ```
    ///
    /// - Parameters:
    ///   - url: The URL of the request.
    ///   - headers: An optional dictionary of headers required for the request.
    ///   - body: An optional body if required by the request.
    ///   - responseType: The type of decodable repsonse, required if not already identified by the return type.
    ///   - decoder: An optional decoder to replace the default `JSONDecoder`.
    ///   - keyDecodingStrategy: A custom `KeyDecodingStrategy` to replace the default value `useDefaultKeys`.
    ///   - dateDecodingStratergy: A custom `DateDecodingStrategy` to replace the default value `deferredToDate`.
    /// - Returns: A `Decodable` item.
    /// - Throws: ``Network/Error``
    public static func put<T: Decodable>(url: URL, headers: [String: String]? = nil, body: Data? = nil, responseType: T.Type = T.self, decoder: JSONDecoder? = nil,
                                         keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate,
                                         fileName: String = #file, functionName: String = #function, lineNumber: Int = #line)
    async throws -> T {
        try await performRequest(url: url, headers: headers, body: body, method: .put, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy,
                                 fileName: fileName, functionName: functionName, lineNumber: lineNumber)
    }

    /// Perform a network request.
    /// - Parameters:
    ///   - url: The URL of the request.
    ///   - headers: An optional dictionary of headers required for the request.
    ///   - body: An optional body if required by the request.
    ///   - method: The method to use for the request, defaults to `get`. Possible options are `delete`, `get`, `post` or `put`.
    ///   - decoder: An optional decoder to replace the default `JSONDecoder`.
    ///   - keyDecodingStrategy: A custom `KeyDecodingStrategy` to replace the default value `useDefaultKeys`.
    ///   - dateDecodingStratergy: A custom `DateDecodingStrategy` to replace the default value `deferredToDate`.
    /// - Returns: A `Decodable` item.
    /// - Throws: ``Network/Error``
    @concurrent
    private static func performRequest<T: Decodable>(url: URL, headers: [String: String]? = nil, body: Data? = nil, method: HTTPMethod = .get, decoder: JSONDecoder? = nil,
                                                     keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate,
                                                     fileName: String = #file, functionName: String = #function, lineNumber: Int = #line
    ) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.httpBody = body

        headers?.forEach { (key, value) in
            request.addValue(value, forHTTPHeaderField: key)
        }

        await debug("Request", data: method.rawValue.log("method"), url.log("path"), context: .network, fileName: fileName, functionName: functionName, lineNumber: lineNumber)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            let decoder = decoder ?? defaultDecoder(keyDecodingStrategy: keyDecodingStrategy, dateDecodingStrategy: dateDecodingStratergy)

            guard let httpResponse = response as? HTTPURLResponse else {
                await raiseError(Error.invalidServerResponse, data: request.url!.log("url"), context: .network)
                throw Error.invalidServerResponse
            }

            await debug("Response", data: method.rawValue.log("method"), url.log("path"), httpResponse.statusCode.log("status_code"), context: .network, fileName: fileName, functionName: functionName, lineNumber: lineNumber)

            guard 200...299 ~= httpResponse.statusCode else {
                throw Error.serverError(data, httpResponse)
            }

            if String(describing: T.self).contains("String") {
                return String(data: data, encoding: .utf8)! as! T
            }

            if httpResponse.statusCode == 204, let emptyData = "{}".data(using: .utf8) {
                return try decoder.decode(T.self, from: emptyData)
            }

            return try decoder.decode(T.self, from: data)
        } catch let decodingError as DecodingError {
            throw Error.decodingError(decodingError)
        } catch let expectedError as Error {
            throw expectedError
        } catch {
            throw Error.unexepctedError(error)
        }
    }

    /// The default `JSONDecoder` object to use.
    /// - Parameters:
    ///   - keyDecodingStrategy: The required `KeyDecodingStrategy` to use.
    ///   - dateDecodingStrategy: The required `DateDecodingStrategy` to use.
    /// - Returns: A `JSONDecodable` decoder.
    private static func defaultDecoder(keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy, dateDecodingStrategy: JSONDecoder.DateDecodingStrategy) -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = keyDecodingStrategy
        decoder.dateDecodingStrategy = dateDecodingStrategy
        return decoder
    }

    // MARK: - NoContent
    /// An empty decodable item, to be used when the returned response body will be empty.
    public struct NoContent: Decodable, Sendable {}

    // MARK: - Error

    /// A localised error enum for throwing errors within the ``Network`` methods.
    ///
    /// ## Topics
    ///
    /// ### Errors
    ///
    /// - ``decodingError(_:)``
    /// - ``invalidServerResponse``
    /// - ``serverError(_:_:)``
    /// - ``unexepctedError(_:)``
    public enum Error: LocalizedError, Identifiable {
        /// A decoding error was thrown while decoding the response.
        case decodingError(DecodingError)
        /// An invalid response returned by the server.
        case invalidServerResponse
        /// A known error returned by the server.
        case serverError(Data, HTTPURLResponse)
        /// An unexpected error.
        case unexepctedError(Swift.Error)

        public var id: String {
            String(describing: self)
        }

        public var errorDescription: String? {
            switch self {
            case .decodingError(let error): "There was an issue decoding the response: \(String(describing: error))"
            case .invalidServerResponse: "An invalid response was received"
            case .serverError(_, let httpResponse): "An error was returned from the server with status code \(httpResponse.statusCode)"
            case .unexepctedError(let error): "Unexpected error: \(String(describing: error))"
            }
        }
    }
}

// MARK: - HTTPMethod
/// REST methods.
enum HTTPMethod: String {
    /// The `DELETE` method.
    case delete = "DELETE"
    /// The `GET` method.
    case get = "GET"
    /// The `POST` method.
    case post = "POST"
    /// The `PUT` method.
    case put = "PUT"
}
