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

/// A single HTTP/2 stream ID.
///
/// Every stream in HTTP/2 has a unique 31-bit stream ID that monotonically increases over the
/// lifetime of the connection. Although it is a 31-bit integer on the wire, it doesn't behave like
/// an arithmetic integer, so SwiftNIO encapsulates it in ``HTTP2StreamID``.
public struct HTTP2StreamID: Sendable {
    /// The stream ID as a positive 32-bit integer sent on the network.
    internal var networkStreamID: Int32

    /// The root stream on an HTTP/2 connection (stream 0).
    ///
    /// Safe to use across all connections to identify stream 0.
    public static let rootStream: HTTP2StreamID = 0

    /// The largest possible stream ID on an HTTP/2 connection.
    ///
    /// Don't use this value to manage a specific stream; use it as a sentinel to “quiesce” an
    /// HTTP/2 connection in a `GOAWAY` frame.
    public static let maxID: HTTP2StreamID = HTTP2StreamID(Int32.max)

    /// A Boolean value that indicates whether this stream ID belongs to a client-initiated stream.
    public var isClientInitiated: Bool {
        self.networkStreamID % 2 == 1
    }

    /// A Boolean value that indicates whether this stream ID belongs to a server-initiated stream.
    public var isServerInitiated: Bool {
        // Noone may initiate the root stream.
        self.networkStreamID % 2 == 0 && self != .rootStream
    }

    /// Creates a stream ID from a signed integer value.
    public init(_ integerID: Int) {
        precondition(integerID >= 0 && integerID <= Int32.max, "\(integerID) is not a valid HTTP/2 stream ID value")
        self.networkStreamID = Int32(integerID)
    }

    /// Creates a stream ID from a 32-bit signed integer value.
    public init(_ integerID: Int32) {
        precondition(integerID >= 0, "\(integerID) is not a valid HTTP/2 stream ID value")
        self.networkStreamID = integerID
    }

    /// Creates a stream ID from a 32-bit value received in a frame, ignoring the most significant bit.
    internal init(networkID: UInt32) {
        self.networkStreamID = Int32(networkID & ~0x8000_0000)
    }
}

// MARK:- Equatable conformance for HTTP2StreamID
extension HTTP2StreamID: Equatable {}

// MARK:- Hashable conformance for HTTP2StreamID
extension HTTP2StreamID: Hashable {}

// MARK:- Comparable conformance for HTTP2StreamID
extension HTTP2StreamID: Comparable {
    public static func < (lhs: HTTP2StreamID, rhs: HTTP2StreamID) -> Bool {
        lhs.networkStreamID < rhs.networkStreamID
    }

    public static func > (lhs: HTTP2StreamID, rhs: HTTP2StreamID) -> Bool {
        lhs.networkStreamID > rhs.networkStreamID
    }

    public static func <= (lhs: HTTP2StreamID, rhs: HTTP2StreamID) -> Bool {
        lhs.networkStreamID <= rhs.networkStreamID
    }

    public static func >= (lhs: HTTP2StreamID, rhs: HTTP2StreamID) -> Bool {
        lhs.networkStreamID >= rhs.networkStreamID
    }
}

// MARK:- CustomStringConvertible conformance for HTTP2StreamID
extension HTTP2StreamID: CustomStringConvertible {
    public var description: String {
        "HTTP2StreamID(\(String(describing: self.networkStreamID)))"
    }
}

// MARK:- ExpressibleByIntegerLiteral conformance for HTTP2StreamID
extension HTTP2StreamID: ExpressibleByIntegerLiteral {
    public typealias IntegerLiteralType = Int32

    public init(integerLiteral value: IntegerLiteralType) {
        precondition(value >= 0 && value <= Int32.max, "\(value) is not a valid HTTP/2 stream ID value")
        self.networkStreamID = value
    }
}

// MARK:- Strideable conformance for HTTP2StreamID
extension HTTP2StreamID: Strideable {
    public typealias Stride = Int

    public func advanced(by n: Stride) -> HTTP2StreamID {
        HTTP2StreamID(self.networkStreamID + Int32(n))
    }

    public func distance(to other: HTTP2StreamID) -> Stride {
        Int(other.networkStreamID - self.networkStreamID)
    }
}

// MARK:- Helper initializers for integer conversion.
extension Int {
    /// Creates an integer holding the numeric value of the specified HTTP/2 stream ID.
    public init(_ http2StreamID: HTTP2StreamID) {
        self = Int(http2StreamID.networkStreamID)
    }
}

extension Int32 {
    /// Creates a 32-bit signed integer holding the numeric value of the specified HTTP/2 stream ID.
    public init(_ http2StreamID: HTTP2StreamID) {
        self = http2StreamID.networkStreamID
    }
}

extension UInt32 {
    /// Creates a 32-bit unsigned integer holding the numeric value of the specified HTTP/2 stream ID.
    init(_ http2StreamID: HTTP2StreamID) {
        self = UInt32(http2StreamID.networkStreamID)
    }
}
