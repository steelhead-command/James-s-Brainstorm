import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "network")

// MARK: - Network Request Protocol

protocol NetworkRequest {
    associatedtype Response: Decodable

    var baseURL: String { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var queryItems: [URLQueryItem] { get }
    var headers: [String: String] { get }
    var cachePolicy: URLRequest.CachePolicy { get }
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
}

// MARK: - Network Error

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case noData
    case cancelled
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid server response"
        case .httpError(let code):
            switch code {
            case 400...499:
                return "Request error (\(code))"
            case 500...599:
                return "Server temporarily unavailable"
            default:
                return "Server error (\(code))"
            }
        case .decodingError(let error):
            return "Data parsing failed: \(error.localizedDescription)"
        case .noData:
            return "No data received"
        case .cancelled:
            return "Request cancelled"
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}

// MARK: - Request Cache Actor

actor RequestCache {
    private var activeRequests: [String: Task<Data, Error>] = [:]

    func getOrCreate(for key: String, task: @escaping () async throws -> Data) async throws -> Data {
        if let existing = activeRequests[key] {
            return try await existing.value
        }

        let newTask = Task<Data, Error> {
            try await task()
        }
        activeRequests[key] = newTask

        do {
            let result = try await newTask.value
            activeRequests.removeValue(forKey: key)
            return result
        } catch {
            activeRequests.removeValue(forKey: key)
            throw error
        }
    }
}

// MARK: - Network Client

class NetworkClient {
    private let session: URLSession
    private let maxRetries: Int
    private let requestCache = RequestCache()

    private static let sharedSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.httpMaximumConnectionsPerHost = 6
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        config.requestCachePolicy = .returnCacheDataElseLoad
        return URLSession(configuration: config)
    }()

    init(session: URLSession? = nil, maxRetries: Int = 3) {
        self.session = session ?? Self.sharedSession
        self.maxRetries = maxRetries
    }

    func execute<R: NetworkRequest>(_ request: R) async throws -> R.Response {
        let urlRequest = try buildURLRequest(from: request)
        let requestKey = urlRequest.url?.absoluteString ?? ""

        let data = try await requestCache.getOrCreate(for: requestKey) {
            try await self.performRequest(urlRequest)
        }

        return try decodeResponse(data, for: R.Response.self)
    }

    private func performRequest(_ urlRequest: URLRequest) async throws -> Data {
        var lastError: Error = NetworkError.unknown(NSError(domain: "", code: 0))

        for attempt in 0..<maxRetries {
            do {
                logger.debug("Request [\(attempt + 1)/\(self.maxRetries)]: \(urlRequest.url?.absoluteString ?? "unknown")")
                let (data, response) = try await session.data(for: urlRequest)

                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NetworkError.invalidResponse
                }

                logger.debug("Response: \(httpResponse.statusCode) for \(urlRequest.url?.absoluteString ?? "unknown")")

                guard (200...299).contains(httpResponse.statusCode) else {
                    throw NetworkError.httpError(statusCode: httpResponse.statusCode)
                }

                return data

            } catch is CancellationError {
                throw NetworkError.cancelled
            } catch {
                lastError = error

                if attempt < maxRetries - 1 && isRetryable(error) {
                    let delay = retryDelay(for: attempt)
                    logger.warning("Request failed (attempt \(attempt + 1)/\(self.maxRetries)), retrying in \(String(format: "%.2f", delay))s: \(error.localizedDescription)")
                    try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                } else {
                    logger.error("Request failed: \(error.localizedDescription)")
                    throw error
                }
            }
        }

        throw lastError
    }

    private func decodeResponse<T: Decodable>(_ data: Data, for type: T.Type) throws -> T {
        let decoder = JSONDecoder()
        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw NetworkError.decodingError(error)
        }
    }

    private func buildURLRequest<R: NetworkRequest>(from request: R) throws -> URLRequest {
        guard var components = URLComponents(string: request.baseURL + request.path) else {
            throw NetworkError.invalidURL
        }

        if !request.queryItems.isEmpty {
            components.queryItems = request.queryItems
        }

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.cachePolicy = request.cachePolicy

        for (key, value) in request.headers {
            urlRequest.setValue(value, forHTTPHeaderField: key)
        }

        return urlRequest
    }

    private func isRetryable(_ error: Error) -> Bool {
        if let urlError = error as? URLError {
            return [.timedOut, .networkConnectionLost, .notConnectedToInternet].contains(urlError.code)
        }
        if let networkError = error as? NetworkError {
            if case .httpError(let code) = networkError {
                return code >= 500
            }
        }
        return false
    }

    private func retryDelay(for attempt: Int) -> TimeInterval {
        let baseDelay = pow(2.0, Double(attempt))
        let jitter = Double.random(in: 0.5...1.5)
        return baseDelay * jitter
    }
}
