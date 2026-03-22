import Foundation

public struct NetworkConfig: Sendable {
    public let baseURL: URL?
    public let commonHeaders: [String: String]
    public let timeoutInterval: TimeInterval

    public init(
        baseURL: URL? = nil,
        commonHeaders: [String: String] = [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ],
        timeoutInterval: TimeInterval = 30
    ) {
        self.baseURL = baseURL
        self.commonHeaders = commonHeaders
        self.timeoutInterval = timeoutInterval
    }
}
