import Foundation

public class Network {
    public init() {}

    /// Send a `DELETE` request using the provided ``URL``.
    /// - Parameters:
    ///   - url: The URL to request.
    ///   - headers: An optional dictionary of headers required for the request.
    ///   - responseType: The type of repsonse, if not already identified by the return type.
    ///   - decoder: A custom decoder to replase the default ``JSONDecoder``.
    ///   - keyDecodingStrategy: A custom key decoding strategy to replace the default `useDefaultKeys`.
    ///   - dateDecodingStratergy: A custom date decoding strategy to replace the default `deferredToDate`.``
    /// - Returns: A ``Decodable`` response or a ``Network.Error``.
    public static func delete<T: Decodable>(url: URL, headers: [String: String]? = nil, responseType: T.Type = T.self, decoder: JSONDecoder? = nil,
                                            keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate)
    async throws -> T {
        try await performRequest(url: url, headers: headers, method: .delete, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy)
    }

    /// Sends a `GET` request using the provided ``URL``.
    /// - Parameters:
    ///   - url: The URL to request.
    ///   - headers: An optional dictionary of headers required for the request.
    ///   - responseType: The type of repsonse, if not already identified by the return type.
    ///   - decoder: An optional decoder, dfeaults to standard ``JSONDecoder``.
    ///   - keyDecodingStrategy: An optional key decoding stratergy, defaults to `useDefaultKeys`.
    ///   - dateDecodingStratergy: An optional date decoding stratergy, defaults to `deferredToDate`.
    /// - Returns: A ``Decodable`` response or a ``Network.Error``.
    public static func get<T: Decodable>(url: URL, headers: [String: String]? = nil, responseType: T.Type = T.self, decoder: JSONDecoder? = nil,
                                         keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate)
    async throws -> T {
        try await performRequest(url: url, headers: headers, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy)
    }
    
    /// Sends a `POST` requst using the provided ``URL`` and optional `Body`.
    /// - Parameters:
    ///   - url: The URL to request.
    ///   - headers: An optional dictionary of headers required for the request.
    ///   - body: An optional body passed in as ``Data`` to be sent with the request.
    ///   - responseType: The type of repsonse, if not already identified by the return type.
    ///   - decoder: An optional decoder, dfeaults to standard ``JSONDecoder``.
    ///   - keyDecodingStrategy: An optional key decoding stratergy, defaults to `useDefaultKeys`.
    ///   - dateDecodingStratergy: An optional date decoding stratergy, defaults to `deferredToDate`.
    /// - Returns: A ``Decodable`` response or a ``Network.Error``.
    public static func post<T: Decodable>(url: URL, headers: [String: String]? = nil, body: Data? = nil, responseType: T.Type = T.self, decoder: JSONDecoder? = nil,
                                          keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate)
    async throws -> T {
        try await performRequest(url: url, headers: headers, body: body, method: .post, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy)
    }

    /// Send a `PUT` request using the provided ``URL`` and optional `Body`.
    /// - Parameters:
    ///   - url: The URL to request.
    ///   - headers: An optional dictionary of headers required for the request.
    ///   - body: An optional body passed in as ``Data`` to be sent with the request.
    ///   - responseType: The type of repsonse, if not already identified by the return type.
    ///   - decoder: A custom decoder to replase the default ``JSONDecoder``.
    ///   - keyDecodingStrategy: A custom key decoding strategy to replace the default `useDefaultKeys`.
    ///   - dateDecodingStratergy: A custom date decoding strategy to replace the default `deferredToDate`.``
    /// - Returns: A ``Decodable`` response or a ``Network.Error``.
    public static func put<T: Decodable>(url: URL, headers: [String: String]? = nil, body: Data? = nil, responseType: T.Type = T.self, decoder: JSONDecoder? = nil,
                                         keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate)
    async throws -> T {
        try await performRequest(url: url, headers: headers, body: body, method: .put, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy)
    }

    /// Perform a network request.
    /// - Parameters:
    ///   - url: The URL to send the request to.
    ///   - headers: Any headers required by the request.
    ///   - body: An optional body to send with the request.
    ///   - method: The method to use for the request, defaults to `.get`.
    ///   - decoder: An optional custom decoder, defaults to ``JSONDecoder()``.
    ///   - keyDecodingStrategy: A custom key decoding strategy, defaults to `useDefaultKeys`.
    ///   - dateDecodingStratergy: A custom date decoding strategy, defaults to `deferredToDate`.``
    /// - Returns: A ``Decodable`` response or a ``Network.Error``.
    private static func performRequest<T: Decodable>(url: URL, headers: [String: String]? = nil, body: Data? = nil, method: HTTPMethod = .get, decoder: JSONDecoder? = nil,
                                              keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys, dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate
    ) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.httpBody = body

        headers?.forEach { (key, value) in
            request.addValue(value, forHTTPHeaderField: key)
        }

        await debug("Request", data: url.log("path"), context: .network)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let decoder = decoder ?? defaultDecoder(keyDecodingStrategy: keyDecodingStrategy, dateDecodingStrategy: dateDecodingStratergy)

            guard let httpResponse = response as? HTTPURLResponse else {
                await raiseError(Error.invalidServerResponse, data: request.url!.log("url"), context: .network)
                throw Error.invalidServerResponse
            }

            await debug("Response", data: url.log("path"), httpResponse.statusCode.log("status_code"), context: .network)

            guard 200...299 ~= httpResponse.statusCode else {
                throw Error.serverError(data, httpResponse)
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

    private static func defaultDecoder(keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy, dateDecodingStrategy: JSONDecoder.DateDecodingStrategy) -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = keyDecodingStrategy
        decoder.dateDecodingStrategy = dateDecodingStrategy
        return decoder
    }

    // MARK: - NoContent
    public struct NoContent: Decodable, Sendable {}

    // MARK: - Error
    public enum Error: LocalizedError, Identifiable {
        case decodingError(DecodingError)
        case invalidServerResponse
        case serverError(Data, HTTPURLResponse)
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
enum HTTPMethod: String {
    case delete = "DELETE"
    case get = "GET"
    case post = "POST"
    case put = "PUT"
}
