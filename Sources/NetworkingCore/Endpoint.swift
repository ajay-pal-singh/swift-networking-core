import Foundation

public struct Endpoint: Sendable {
    public let path: String
    public let method: HTTPMethod
    public let queryItems: [URLQueryItem]
    public let headers: [String: String]
    public let body: Data?

    public init(
        path: String,
        method: HTTPMethod,
        queryItems: [URLQueryItem] = [],
        headers: [String: String] = [:],
        body: Data? = nil
    ) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.headers = headers
        self.body = body
    }

    func buildRequest(baseURL: URL?, commonHeaders: [String: String]) throws -> URLRequest {
        let resolvedURL = try resolveURL(baseURL: baseURL)
        var request = URLRequest(url: resolvedURL)
        request.httpMethod = method.rawValue
        request.httpBody = body
        request.allHTTPHeaderFields = commonHeaders.merging(headers) { _, new in new }
        return request
    }

    private func resolveURL(baseURL: URL?) throws -> URL {
        if let absoluteURL = URL(string: path), absoluteURL.scheme != nil {
            return try appendQueryItems(to: absoluteURL)
        }

        guard let baseURL else {
            throw NetworkError.invalidURL
        }

        let normalizedPath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        let targetURL = baseURL.appendingPathComponent(normalizedPath)
        return try appendQueryItems(to: targetURL)
    }

    private func appendQueryItems(to url: URL) throws -> URL {
        guard !queryItems.isEmpty else { return url }

        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let existingItems = components?.queryItems ?? []
        components?.queryItems = existingItems + queryItems

        if let query = components?.percentEncodedQuery, query.contains("+") {
            components?.percentEncodedQuery = query.replacingOccurrences(of: "+", with: "%2B")
        }

        guard let finalURL = components?.url else {
            throw NetworkError.invalidURL
        }

        return finalURL
    }
}
