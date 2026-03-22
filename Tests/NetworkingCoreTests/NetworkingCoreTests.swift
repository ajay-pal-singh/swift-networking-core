import Foundation
import Testing
@testable import NetworkingCore

@Suite(.serialized)
struct NetworkingCoreTests {
    private func makeService(baseURL: URL = URL(string: "https://api.example.com")!) -> NetworkService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: configuration)
        let config = NetworkConfig(baseURL: baseURL)
        return NetworkService(config: config, session: session)
    }

    @Test
    func requestDecodesSuccessfulResponse() async throws {
        await RequestHandlerStorage.shared.set { request in
            #expect(request.url?.absoluteString == "https://api.example.com/users/1")
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            let body = try JSONEncoder().encode(UserDTO(id: 1, name: "Ajay"))
            return (response, body)
        }

        let service = makeService()
        let endpoint = Endpoint(path: "/users/1", method: .get)
        let result = try await service.request(endpoint, as: UserDTO.self)

        #expect(result == UserDTO(id: 1, name: "Ajay"))
    }

    @Test
    func requestMapsNotFoundStatus() async throws {
        await RequestHandlerStorage.shared.set { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 404, httpVersion: nil, headerFields: nil)!
            return (response, Data())
        }

        let service = makeService()
        let endpoint = Endpoint(path: "/missing", method: .get)

        await #expect(throws: NetworkError.notFound) {
            let _: UserDTO = try await service.request(endpoint, as: UserDTO.self)
        }
    }

    @Test
    func endpointBuildsAbsoluteURLAndPreservesPlusSignInQuery() throws {
        let endpoint = Endpoint(
            path: "https://example.com/search",
            method: .get,
            queryItems: [URLQueryItem(name: "q", value: "a+b")]
        )

        let request = try endpoint.buildRequest(baseURL: nil, commonHeaders: [:])
        #expect(request.url?.absoluteString == "https://example.com/search?q=a%2Bb")
    }

    @Test
    func requestReturnsEmptyResponseForEmptyBody() async throws {
        await RequestHandlerStorage.shared.set { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 204, httpVersion: nil, headerFields: nil)!
            return (response, Data())
        }

        let service = makeService()
        let endpoint = Endpoint(path: "/empty", method: .delete)
        let result = try await service.request(endpoint, as: EmptyResponse.self)

        _ = result
    }
}

private struct UserDTO: Codable, Equatable {
    let id: Int
    let name: String
}
