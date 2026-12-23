//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftNIO open source project
//
// Copyright (c) 2017-2018 Apple Inc. and the SwiftNIO project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftNIO project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

import NIOCore

/// An event fired whenever an HTTP/2 stream closes.
///
/// Fires whether the stream closes normally, through `RST_STREAM`, or through `GOAWAY`. Normal
/// closure sets ``reason`` to `nil`. Closure by `GOAWAY` sets ``reason`` to
/// ``HTTP2ErrorCode/refusedStream``, indicating that the remote peer didn't process the stream.
/// Closure by `RST_STREAM` sets ``reason`` to the error code sent in the `RST_STREAM` frame.
public struct StreamClosedEvent: Sendable {
    /// The stream ID of the closed stream.
    public let streamID: HTTP2StreamID

    /// The reason for stream closure, or nil if the stream closed without error.
    ///
    /// When non-nil, this ``HTTP2ErrorCode`` indicates why the stream closed.
    public let reason: HTTP2ErrorCode?

    public init(streamID: HTTP2StreamID, reason: HTTP2ErrorCode?) {
        self.streamID = streamID
        self.reason = reason
    }
}

extension StreamClosedEvent: Hashable {}

/// An event fired whenever an HTTP/2 flow control window changes.
///
/// Includes changes to the connection flow control window, signaled by ``streamID`` equal to
/// ``HTTP2StreamID/rootStream``.
public struct NIOHTTP2WindowUpdatedEvent: Sendable {
    /// The stream ID whose window changed, or the root stream if the connection window changed.
    ///
    /// Equal to ``HTTP2StreamID/rootStream`` for connection-level window updates.
    public let streamID: HTTP2StreamID

    /// The new inbound window size for this stream, or nil if this stream is half-closed.
    public var inboundWindowSize: Int? {
        get {
            self._inboundWindowSize.map { Int($0) }
        }
        set {
            self._inboundWindowSize = newValue.map { Int32($0) }
        }
    }

    /// The new outbound window size for this stream, or nil if this stream is half-closed.
    public var outboundWindowSize: Int? {
        get {
            self._outboundWindowSize.map { Int($0) }
        }
        set {
            self._outboundWindowSize = newValue.map { Int32($0) }
        }
    }

    private var _inboundWindowSize: Int32?

    private var _outboundWindowSize: Int32?

    public init(streamID: HTTP2StreamID, inboundWindowSize: Int?, outboundWindowSize: Int?) {
        // We use Int here instead of Int32. Nonetheless, the value must fit in the Int32 range.
        precondition(inboundWindowSize == nil || inboundWindowSize! <= Int(HTTP2FlowControlWindow.maxSize))
        precondition(outboundWindowSize == nil || outboundWindowSize! <= Int(HTTP2FlowControlWindow.maxSize))
        precondition(inboundWindowSize == nil || inboundWindowSize! >= Int(Int32.min))
        precondition(outboundWindowSize == nil || outboundWindowSize! >= Int(Int32.min))

        self.streamID = streamID
        self._inboundWindowSize = inboundWindowSize.map { Int32($0) }
        self._outboundWindowSize = outboundWindowSize.map { Int32($0) }
    }
}

extension NIOHTTP2WindowUpdatedEvent: Hashable {}

/// An event fired whenever an HTTP/2 stream is created.
public struct NIOHTTP2StreamCreatedEvent: Sendable {
    /// The stream ID of the created stream.
    public let streamID: HTTP2StreamID

    /// The initial local stream window size, or nil if this stream can never send data.
    public let localInitialWindowSize: UInt32?

    /// The initial remote stream window size, or nil if this stream can never receive data.
    @available(*, deprecated, renamed: "remoteInitialWindowSize")
    public var remoteInitialWidowSize: UInt32? {
        self.remoteInitialWindowSize
    }

    /// The initial remote stream window size, or nil if this stream can never receive data.
    public let remoteInitialWindowSize: UInt32?

    public init(streamID: HTTP2StreamID, localInitialWindowSize: UInt32?, remoteInitialWindowSize: UInt32?) {
        self.streamID = streamID
        self.localInitialWindowSize = localInitialWindowSize
        self.remoteInitialWindowSize = remoteInitialWindowSize
    }
}

extension NIOHTTP2StreamCreatedEvent: Hashable {}

/// An event fired whenever all remote stream flow control windows change in bulk.
///
/// Occurs when an `ACK` arrives for a local `SETTINGS` frame that changes
/// `SETTINGS_INITIAL_WINDOW_SIZE`. Fires only when the local peer changes its settings.
public struct NIOHTTP2BulkStreamWindowChangeEvent: Sendable {
    /// The change in the remote stream window sizes.
    public let delta: Int

    public init(delta: Int) {
        self.delta = delta
    }
}

extension NIOHTTP2BulkStreamWindowChangeEvent: Hashable {}
