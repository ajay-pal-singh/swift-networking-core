# Examples

## Query Items

```swift
let endpoint = Endpoint(
    path: "/search",
    method: .get,
    queryItems: [
        URLQueryItem(name: "q", value: "swift"),
        URLQueryItem(name: "page", value: "1")
    ]
)
```

## Common Headers

```swift
let config = NetworkConfig(
    baseURL: URL(string: "https://api.example.com"),
    commonHeaders: [
        "Accept": "application/json",
        "Content-Type": "application/json",
        "X-App-Platform": "iOS"
    ]
)
```

## Handling Errors

```swift
do {
    let user: User = try await service.request(endpoint, as: User.self)
    print(user)
} catch let error as NetworkError {
    switch error {
    case .unauthorized:
        print("Session expired")
    case .notFound:
        print("Record not found")
    case .timeout:
        print("Request timed out")
    default:
        print(error.localizedDescription)
    }
}
```

## Absolute URLs

```swift
let endpoint = Endpoint(
    path: "https://cdn.example.com/config.json",
    method: .get
)
```
