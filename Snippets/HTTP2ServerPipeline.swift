//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftNIO open source project
//
// Copyright (c) 2026 Apple Inc. and the SwiftNIO project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftNIO project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

// snippet.hide
import NIOCore
import NIOHTTP2

func configureServer(channel: any Channel) -> EventLoopFuture<HTTP2StreamMultiplexer> {
    // snippet.show
    // snippet.serverPipeline
    channel.configureHTTP2Pipeline(mode: .server) { streamChannel -> EventLoopFuture<Void> in
        // This closure runs once for each new HTTP/2 stream on the connection.
        streamChannel.eventLoop.makeSucceededVoidFuture()
    }
    // snippet.end
}
