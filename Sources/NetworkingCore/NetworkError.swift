import Foundation

public enum NetworkError: Error, LocalizedError, Equatable, Sendable {
    case invalidURL
    case invalidResponse
    case emptyResponse
    case noInternetConnection
    case timeout
    case unauthorized
    case notFound
    case badRequest
    case serverError(statusCode: Int)
    case unexpectedStatusCode(Int)
    case decodingError(String)
    case transportError(String)
    case unknown

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response"
        case .emptyResponse:
            return "Response body is empty"
        case .noInternetConnection:
            return "No internet connection"
        case .timeout:
            return "Request timed out"
        case .unauthorized:
            return "Unauthorized request"
        case .notFound:
            return "Requested resource was not found"
        case .badRequest:
            return "Bad request"
        case .serverError(let statusCode):
            return "Server error with status code \(statusCode)"
        case .unexpectedStatusCode(let statusCode):
            return "Unexpected status code \(statusCode)"
        case .decodingError(let message):
            return "Decoding failed: \(message)"
        case .transportError(let message):
            return "Transport error: \(message)"
        case .unknown:
            return "Unknown network error"
        }
    }

    static func from(_ error: Error) -> NetworkError {
        if let networkError = error as? NetworkError {
            return networkError
        }

        if let urlError = error as? URLError {
            switch urlError.code {
            case .timedOut:
                return .timeout
            case .notConnectedToInternet:
                return .noInternetConnection
            default:
                return .transportError(urlError.localizedDescription)
            }
        }

        return .transportError(error.localizedDescription)
    }
}
