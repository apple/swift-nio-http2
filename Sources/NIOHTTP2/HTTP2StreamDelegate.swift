//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftNIO open source project
//
// Copyright (c) 2023 Apple Inc. and the SwiftNIO project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftNIO project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

import NIOCore

/// A delegate notified when the HTTP/2 stream multiplexer creates or closes streams.
///
/// Use with ``NIOHTTP2Handler`` and its stream multiplexer.
public protocol NIOHTTP2StreamDelegate: Sendable {
    /// Notifies the delegate that the multiplexer created a new HTTP/2 stream with the specified ID.
    func streamCreated(_ id: HTTP2StreamID, channel: Channel)

    /// Notifies the delegate that the HTTP/2 stream with the specified ID closed.
    func streamClosed(_ id: HTTP2StreamID, channel: Channel)
}
