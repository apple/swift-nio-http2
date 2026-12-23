# SwiftNIO HTTP/2

Add HTTP/2 support to Swift projects using [SwiftNIO](https://github.com/apple/swift-nio). To get started, see the [API documentation](https://swiftpackageindex.com/apple/swift-nio-http2/main/documentation/niohttp2).

## Building

`swift-nio-http2` is a Swift Package Manager project. Build and test it with:

```bash
$ swift build
$ swift test
```

## Versions

Like the rest of the SwiftNIO family, `swift-nio-http2` follows [SemVer 2.0.0](https://semver.org/#semantic-versioning-200) with a separate document declaring [SwiftNIO's Public API](https://github.com/apple/swift-nio/blob/main/docs/public-api.md).

### SwiftNIO HTTP/2 1.x

`swift-nio-http2` 1.x is a pure-Swift implementation of the HTTP/2 protocol for SwiftNIO. It's part of the SwiftNIO 2 family of repositories and depends on [`swift-nio`](https://github.com/apple/swift-nio) and [`swift-atomics`](https://github.com/apple/swift-atomics). As the latest version, it lives on the [`main`](https://github.com/apple/swift-nio-http2) branch.

To depend on `swift-nio-http2`, add the following entry to `dependencies` in your `Package.swift`:

```swift
.package(url: "https://github.com/apple/swift-nio-http2.git", from: "1.19.2"),
```

The following table lists the minimum Swift version for each SwiftNIO HTTP/2 release:

SwiftNIO HTTP/2     | Minimum Swift version
--------------------|----------------------
`1.0.0 ..< 1.18.0`  | 5.0
`1.18.0 ..< 1.21.0` | 5.2
`1.21.0 ..< 1.23.0` | 5.4
`1.24.0 ..< 1.27.0` | 5.5.2
`1.27.0 ..< 1.29.0` | 5.6
`1.29.0 ..< 1.31.0` | 5.7
`1.31.0 ..< 1.37.0` | 5.8
`1.37.0 ..< 1.39.0` | 5.9
`1.39.0 ..< 1.43.0` | 6.0
`1.43.0 ..< 1.47.0` | 6.1
`1.47.0 ..<`        | 6.2

### SwiftNIO HTTP/2 0.x

The legacy `swift-nio-http2` 0.x release is part of the SwiftNIO 1 family of repositories, works on Swift 4.1 and newer, and requires [nghttp2](https://nghttp2.org) on your system. Find the source code on the [`nghttp2-support-branch`](https://github.com/apple/swift-nio-http2/tree/nghttp2-support-branch) branch.

## Developing SwiftNIO HTTP/2

Developing SwiftNIO HTTP/2 works like any other Swift Package Manager project, with a few contribution processes to follow. For details, see [`CONTRIBUTING.md`](/CONTRIBUTING.md) in this repository.

