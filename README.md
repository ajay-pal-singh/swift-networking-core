# NetworkingCore

`NetworkingCore` is a small Swift Package Manager library for simple, testable HTTP networking with async/await.

It gives you a lightweight `Endpoint` model, a focused `NetworkService`, consistent error mapping, and easy `URLSession` injection for tests without forcing a large abstraction layer, third-party dependency, or opinionated architecture.

## Why This Exists

Many networking libraries are powerful, but they are often more than you need for small and medium Swift projects:

- large API surface
- heavy abstractions
- callback-era design carried forward
- difficult mocking or test setup
- app-specific wrappers built on top of them anyway

`NetworkingCore` is intentionally narrow. It solves the common baseline problems:

- building requests from a simple endpoint definition
- handling JSON APIs with async/await
- mapping common HTTP failures into predictable errors
- keeping the networking layer easy to test
- staying close to native `URLSession`

## What It Includes

- `Endpoint` for path, method, query items, headers, and body
- `NetworkService` for decoded requests, empty-body requests, and raw-data requests
- `NetworkConfig` for base URL, common headers, and timeout configuration
- `NetworkError` for transport and HTTP status mapping
- unit tests using a custom `URLProtocol`

## Platform & Swift Requirements

- Swift 6+
- iOS 15+, macOS 12+, tvOS 15+, watchOS 8+ (adjust as needed for your project)

## Why It Fits Some Projects Well

This library is intentionally narrow. It fits well when you want:

- a small API surface
- native async/await networking
- less abstraction over `URLSession`
- easier testing than ad hoc networking code spread across features
- a clean foundation that can be extended in app code when needed

In short: it is designed for teams that want a simple networking foundation, not a large framework.

## Installation

```swift
.package(url: "https://github.com/ajay-pal-singh/swift-networking-core.git", from: "1.0.0")

