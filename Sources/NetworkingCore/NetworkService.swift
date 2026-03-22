import Foundation

public protocol NetworkServiceProtocol: Sendable {
    func request<T: Decodable>(_ endpoint: Endpoint, as type: T.Type) async throws -> T
    func request(_ endpoint: Endpoint) async throws
    func requestData(_ endpoint: Endpoint) async throws -> Data
}

public struct NetworkService: NetworkServiceProtocol {
    private let config: NetworkConfig
    private let session: URLSession
    private let decoder: JSONDecoder

    public init(
        config: NetworkConfig,
        session: URLSession = .shared,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.config = config
        self.session = session
        self.decoder = decoder
    }

    public func request<T: Decodable>(_ endpoint: Endpoint, as type: T.Type = T.self) async throws -> T {
        let data = try await performRequest(endpoint)

        if data.isEmpty, T.self == EmptyResponse.self {
            return EmptyResponse() as! T
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingError(error.localizedDescription)
        }
    }

    public func request(_ endpoint: Endpoint) async throws {
        _ = try await performRequest(endpoint)
    }

    public func requestData(_ endpoint: Endpoint) async throws -> Data {
        try await performRequest(endpoint)
    }

    private func performRequest(_ endpoint: Endpoint) async throws -> Data {
        var request = try endpoint.buildRequest(
            baseURL: config.baseURL,
            commonHeaders: config.commonHeaders
        )
        request.timeoutInterval = config.timeoutInterval

        do {
            let (data, response) = try await session.data(for: request)
            try validate(response: response)
            return data
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.from(error)
        }
    }

    private func validate(response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200 ... 299:
            return
        case 400:
            throw NetworkError.badRequest
        case 401:
            throw NetworkError.unauthorized
        case 404:
            throw NetworkError.notFound
        case 500 ... 599:
            throw NetworkError.serverError(statusCode: httpResponse.statusCode)
        default:
            throw NetworkError.unexpectedStatusCode(httpResponse.statusCode)
        }
    }
}
