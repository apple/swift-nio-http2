//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftNIO open source project
//
// Copyright (c) 2017-2021 Apple Inc. and the SwiftNIO project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftNIO project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

import NIOCore

/// An HTTP/2 error code.
///
/// HTTP/2 uses error codes to communicate to remote peers what went wrong on either a stream or
/// a connection. This data type models that underlying representation.
public struct HTTP2ErrorCode: Sendable {
    /// The underlying network representation of the error code.
    public var networkCode: Int {
        get {
            Int(self._networkCode)
        }
        set {
            self._networkCode = UInt32(newValue)
        }
    }

    /// The underlying network representation of the error code.
    fileprivate var _networkCode: UInt32

    /// Creates an HTTP/2 error code from the specified network value.
    public init(networkCode: Int) {
        self._networkCode = UInt32(networkCode)
    }

    /// Creates an HTTP/2 error code from a 32-bit network integer.
    internal init(_ networkInteger: UInt32) {
        self._networkCode = networkInteger
    }

    /// The associated condition isn't a result of an error.
    ///
    /// For example, a `GOAWAY` frame includes this code to indicate graceful connection shutdown.
    public static let noError = HTTP2ErrorCode(networkCode: 0x0)

    /// The endpoint detected an unspecified protocol error when no more specific error code applies.
    public static let protocolError = HTTP2ErrorCode(networkCode: 0x01)

    /// The endpoint encountered an unexpected internal error.
    public static let internalError = HTTP2ErrorCode(networkCode: 0x02)

    /// The endpoint detected that its peer violated the flow-control protocol.
    public static let flowControlError = HTTP2ErrorCode(networkCode: 0x03)

    /// The endpoint sent a `SETTINGS` frame but didn't receive a prompt response.
    public static let settingsTimeout = HTTP2ErrorCode(networkCode: 0x04)

    /// The endpoint received a frame after a stream was half-closed.
    public static let streamClosed = HTTP2ErrorCode(networkCode: 0x05)

    /// The endpoint received a frame with an invalid size.
    public static let frameSizeError = HTTP2ErrorCode(networkCode: 0x06)

    /// The endpoint refused the stream before performing any application processing.
    public static let refusedStream = HTTP2ErrorCode(networkCode: 0x07)

    /// Indicates that the endpoint no longer needs the stream.
    public static let cancel = HTTP2ErrorCode(networkCode: 0x08)

    /// The endpoint can't maintain the header compression context for the connection.
    public static let compressionError = HTTP2ErrorCode(networkCode: 0x09)

    /// The connection established for a `CONNECT` request was reset or closed abnormally.
    public static let connectError = HTTP2ErrorCode(networkCode: 0x0a)

    /// The endpoint detected that its peer exhibits behavior that might generate excessive load.
    public static let enhanceYourCalm = HTTP2ErrorCode(networkCode: 0x0b)

    /// The underlying transport doesn't meet minimum security requirements.
    public static let inadequateSecurity = HTTP2ErrorCode(networkCode: 0x0c)

    /// The endpoint requires HTTP/1.1 instead of HTTP/2.
    public static let http11Required = HTTP2ErrorCode(networkCode: 0x0d)
}

extension HTTP2ErrorCode: Equatable {}

extension HTTP2ErrorCode: Hashable {}

extension HTTP2ErrorCode: CustomDebugStringConvertible {
    public var debugDescription: String {
        let errorCodeDescription: String
        switch self {
        case .noError:
            errorCodeDescription = "No Error"
        case .protocolError:
            errorCodeDescription = "ProtocolError"
        case .internalError:
            errorCodeDescription = "Internal Error"
        case .flowControlError:
            errorCodeDescription = "Flow Control Error"
        case .settingsTimeout:
            errorCodeDescription = "Settings Timeout"
        case .streamClosed:
            errorCodeDescription = "Stream Closed"
        case .frameSizeError:
            errorCodeDescription = "Frame Size Error"
        case .refusedStream:
            errorCodeDescription = "Refused Stream"
        case .cancel:
            errorCodeDescription = "Cancel"
        case .compressionError:
            errorCodeDescription = "Compression Error"
        case .connectError:
            errorCodeDescription = "Connect Error"
        case .enhanceYourCalm:
            errorCodeDescription = "Enhance Your Calm"
        case .inadequateSecurity:
            errorCodeDescription = "Inadequate Security"
        case .http11Required:
            errorCodeDescription = "HTTP/1.1 Required"
        default:
            errorCodeDescription = "Unknown Error"
        }

        return "HTTP2ErrorCode<0x\(String(self.networkCode, radix: 16)) \(errorCodeDescription)>"
    }
}

extension UInt32 {
    /// Creates a 32-bit unsigned integer corresponding to the specified HTTP/2 error code.
    public init(http2ErrorCode code: HTTP2ErrorCode) {
        self = code._networkCode
    }
}

extension Int {
    /// Creates an integer corresponding to the specified HTTP/2 error code.
    public init(http2ErrorCode code: HTTP2ErrorCode) {
        self = code.networkCode
    }
}

extension ByteBuffer {
    /// Serializes an HTTP/2 error code into this buffer in network byte order.
    ///
    /// - Parameters:
    ///   - code: The ``HTTP2ErrorCode`` to serialize.
    /// - Returns: The number of bytes written.
    public mutating func write(http2ErrorCode code: HTTP2ErrorCode) -> Int {
        self.writeInteger(UInt32(http2ErrorCode: code))
    }
}
