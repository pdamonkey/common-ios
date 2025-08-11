import Foundation

public enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
}

public class Network {
    public init() {}
    
    /// Sends a `GET` requst using the provided ``URL``.
    /// - Parameters:
    ///   - url: the URL to request.
    ///   - headers: optional dictionary of headers required for the request.
    ///   - decoder: an optional decoder, dfeaults to standard ``JSONDecoder``.
    ///   - keyDecodingStrategy: an optional key decoding stratergy, defaults to `useDefaultKeys`.
    ///   - dateDecodingStratergy: an optional date decoding stratergy, defaults to `deferredToDate`.
    /// - Returns: a ``Decodable`` response or a ``Network.Error``.
    public static func get<T: Decodable>(url: URL, headers: [String: String]? = nil, decoder: JSONDecoder? = nil, keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys,
                                         dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate) async throws -> T {
        try await performRequest(url: url, headers: headers, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy)
    }
    
    /// Sends a `POST` requst using the provided ``URL`` and optional `Body`.
    /// - Parameters:
    ///   - url: the URL to request.
    ///   - headers: an optional dictionary of headers required for the request.
    ///   - body: an optional body passed in as ``Data``.
    ///   - decoder: an optional decoder, dfeaults to standard ``JSONDecoder``.
    ///   - keyDecodingStrategy: an optional key decoding stratergy, defaults to `useDefaultKeys`.
    ///   - dateDecodingStratergy: an optional date decoding stratergy, defaults to `deferredToDate`.
    /// - Returns: a ``Decodable`` response or a ``Network.Error``.
    public static func post<T: Decodable>(url: URL, headers: [String: String]? = nil,  body: Data? = nil, decoder: JSONDecoder? = nil, keyDecodingStrategy: JSONDecoder.KeyDecodingStrategy = .useDefaultKeys,
                                          dateDecodingStratergy: JSONDecoder.DateDecodingStrategy = .deferredToDate) async throws -> T {
        try await performRequest(url: url, headers: headers, method: .post, body: body, decoder: decoder, keyDecodingStrategy: keyDecodingStrategy, dateDecodingStratergy: dateDecodingStratergy)
    }

    private static func performRequest<T: Decodable>(url: URL, headers: [String: String]? = nil, method: HTTPMethod = .get, body: Data? = nil, decoder: JSONDecoder? = nil,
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

            guard 200...299 ~= httpResponse.statusCode else {
                throw Error.serverError(data, httpResponse)
            }

            await debug("Response", data: url.log("path"), httpResponse.statusCode.log("status_code"), context: .network)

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

    // MARK: - Error
    public enum Error: LocalizedError, Identifiable {
        case decodingError(DecodingError)
        case invalidServerResponse
        case serverError(Data, HTTPURLResponse)
        case unexepctedError(Swift.Error)

        public var errorDescription: String? {
            switch self {
            case .decodingError(let error): "There was an issue decoding the response: \(String(describing: error))"
            case .invalidServerResponse: "An invalid response was received"
            case .serverError(_, let httpResponse): "An error was returned from the server with status code \(httpResponse.statusCode)"
            case .unexepctedError(let error): "Unexpected error: \(String(describing: error))"
            }
        }

        public var id: String {
            String(describing: self)
        }
    }
}
