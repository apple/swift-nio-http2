//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftNIO open source project
//
// Copyright (c) 2025 Apple Inc. and the SwiftNIO project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftNIO project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

import NIOCore
import NIOHPACK

/// A delegate notified when HTTP/2 frames are written to the connection channel.
///
/// ``NIOHTTP2Handler`` calls this delegate on the channel's event loop, so avoid expensive or
/// blocking work in your implementation.
public protocol NIOHTTP2FrameDelegate {
    /// Notifies the delegate that the connection channel wrote an HTTP/2 frame.
    ///
    /// - Parameters:
    ///   - frame: The frame written to the connection channel.
    func wroteFrame(_ frame: HTTP2Frame)
}
