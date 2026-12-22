# ``NIOHTTP2``

Add HTTP/2 support to SwiftNIO clients and servers.

## Overview

### Getting started

``NIOHTTP2`` provides types that make working with HTTP/2 practical in SwiftNIO. The simplest way to start is to use the pipeline helpers to configure an HTTP/2 `ChannelPipeline`. For example, to configure an HTTP/2 server, use `Channel.configureHTTP2Pipeline`:

```swift
channel.configureHTTP2Pipeline(mode: .server) { streamChannel -> EventLoopFuture<Void> in
    // This closure runs once for each new HTTP/2 stream on the connection.
}
```

HTTP/2 typically negotiates over a TLS handshake using ALPN. SwiftNIO supports several TLS implementations for this purpose. For example, using [`swift-nio-ssl`](https://github.com/apple/swift-nio-ssl):

```swift
var serverConfig = TLSConfiguration.makeServerConfiguration(certificateChain: certificateChain, privateKey: sslPrivateKey)
serverConfig.applicationProtocols = NIOHTTP2SupportedALPNProtocols
// Configure the SSL context shared by all SSL handlers.

let sslContext = try! NIOSSLContext(configuration: serverConfig)
channel.addHandler(NIOSSLServerHandler(context: sslContext).flatMap {
    channel.configureHTTP2Pipeline(mode: .server) { streamChannel -> EventLoopFuture<Void> in
        // This closure runs once for each new HTTP/2 stream on the connection.
    }
}
```

Several other helpers are available for configuring HTTP/2 pipelines.

## Topics

### Core channel handlers

- ``NIOHTTP2Handler``
- ``HTTP2StreamMultiplexer``

### HTTP/2 and HTTP/1.1 compatibility

- ``HTTP2FramePayloadToHTTP1ClientCodec``
- ``HTTP2FramePayloadToHTTP1ServerCodec``
- ``HTTP2ToHTTP1ClientCodec``
- ``HTTP2ToHTTP1ServerCodec``

### Frames and frame payloads

- ``HTTP2Frame``
- ``HTTP2PingData``
- ``HTTP2StreamID``
- ``HTTP2Settings``
- ``HTTP2Setting``
- ``HTTP2SettingsParameter``
- ``HTTP2ErrorCode``

### User inbound events

- ``NIOHTTP2StreamCreatedEvent``
- ``NIOHTTP2WindowUpdatedEvent``
- ``NIOHTTP2BulkStreamWindowChangeEvent``
- ``StreamClosedEvent``

### Stream channel options

- ``HTTP2StreamChannelOptions``
- ``StreamIDOption``

### Errors

- ``NIOHTTP2Errors``
- ``NIOHTTP2Error``
- ``NIOHTTP2StreamState``

### Default values

- ``NIOHTTP2SupportedALPNProtocols``
- ``nioDefaultSettings``
