# Multiplexing for maintainers

Explore how SwiftNIO HTTP/2 implements legacy and inline stream multiplexing and how the internal types fit together.

## Overview

The term “multiplexer” appears in many types across ``NIOHTTP2``. This article explains the two stream multiplexing approaches and how the internal pieces connect.

This guide is intended for _library maintainers_, although library users can find it helpful too. It isn't a comprehensive reference and assumes a high-level understanding of the library's structure.

``NIOHTTP2`` supports two multiplexing approaches:

1. _Legacy_ multiplexing, implemented as a separate `ChannelHandler`.
2. _Inline_ multiplexing, implemented inside ``NIOHTTP2Handler``.

### Legacy multiplexing

The _legacy_ multiplexer is a separate `ChannelHandler`, ``HTTP2StreamMultiplexer``, that maintains open child channels keyed by stream ID. It receives frames and channel events from ``NIOHTTP2Handler``, handles or propagates them to the matching child channel, or forwards them down the connection channel. This approach relies heavily on inbound user events to pass state between ``NIOHTTP2Handler`` and ``HTTP2StreamMultiplexer``.

Each child channel is wrapped in a `MultiplexerAbstractChannel`, which wraps an `HTTP2StreamChannel` in one of two payload modes:

1. ``HTTP2Frame/FramePayload``
2. ``HTTP2Frame`` (deprecated; see [Issue 214](https://github.com/apple/swift-nio-http2/issues/214) for context)

### Inline multiplexing

_Inline_ multiplexing is the newer approach, implemented directly inside ``NIOHTTP2Handler`` through `NIOHTTP2Handler.InlineStreamMultiplexer`. It reduces multiplexing overhead by avoiding out-of-band user inbound events. Like the legacy multiplexer, it tracks open stream channels and propagates events to them directly.

### How they fit together

Supporting both approaches explains why many types include “multiplexer” in their names.

``NIOHTTP2Handler`` abstracts over both approaches using the `HTTP2InboundStreamMultiplexer` protocol. The two implementations (`LegacyInboundStreamMultiplexer` and `InlineStreamMultiplexer`) live in an `enum` named `NIOHTTP2Handler.InboundStreamMultiplexer`, which ``NIOHTTP2Handler`` holds internally.

- `LegacyInboundStreamMultiplexer` forwards events down the channel pipeline to ``HTTP2StreamMultiplexer``, which delegates to `HTTP2CommonInboundStreamMultiplexer`.
- `InlineStreamMultiplexer` calls `HTTP2CommonInboundStreamMultiplexer` directly.

Because ``NIOHTTP2Handler`` propagates events to `InboundStreamMultiplexer` and _also_ forwards events down the channel pipeline, some methods on `LegacyInboundStreamMultiplexer` are no-ops to prevent delivering events twice.

### Key types

- **``NIOHTTP2Handler``**: A `public` `ChannelHandler` that decodes bytes into ``HTTP2Frame`` values and encodes frames back to bytes. In inline mode, you create outbound streams through ``NIOHTTP2Handler/StreamMultiplexer``, while `NIOHTTP2Handler.InboundStreamMultiplexer` demultiplexes inbound streams.
- **`HTTP2InboundStreamMultiplexer`**: An `internal` protocol that demultiplexes inbound events (frames, errors, and so on) into streams.
- **`NIOHTTP2Handler.InboundStreamMultiplexer`**: An `internal` enum with two cases conforming to `HTTP2InboundStreamMultiplexer`, stored inside ``NIOHTTP2Handler``.
- **``NIOHTTP2Handler/StreamMultiplexer``**: A `public` struct wrapping `HTTP2InboundStreamMultiplexer` to provide API for creating outbound streams.
- **``HTTP2StreamMultiplexer``**: A `public` `ChannelHandler` for _legacy_ multiplexing that also lets you create outbound streams. Most of its implementation delegates to `HTTP2CommonInboundStreamMultiplexer`.
- **`LegacyInboundStreamMultiplexer`**: An `internal` struct conforming to `HTTP2InboundStreamMultiplexer` that forwards events down the channel pipeline to ``HTTP2StreamMultiplexer`` (one of the two cases of `NIOHTTP2Handler.InboundStreamMultiplexer`).
- **`HTTP2CommonInboundStreamMultiplexer`**: An `internal` struct that holds the set of open streams keyed by stream ID and propagates events to them.
- **`InlineStreamMultiplexer`**: An `internal` struct conforming to `HTTP2InboundStreamMultiplexer` that forwards events directly to `HTTP2CommonInboundStreamMultiplexer` (the second case of `NIOHTTP2Handler.InboundStreamMultiplexer`).
- **`MultiplexerAbstractChannel`**: An `internal` enum with two cases wrapping an `HTTP2StreamChannel` for either ``HTTP2Frame`` or ``HTTP2Frame/FramePayload`` data.
