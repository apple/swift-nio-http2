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

public protocol NIOHPACKError: Error, Equatable {}

/// Errors that `NIOHPACK` throws while encoding or decoding header blocks.
public enum NIOHPACKErrors: Sendable {
    /// An error indicating that an indexed header referenced an index outside the header tables.
    public struct InvalidHeaderIndex: NIOHPACKError {
        /// The offending index.
        public let suppliedIndex: Int

        /// The highest available index.
        public let availableIndex: Int
    }

    /// An error indicating that a header block referenced a valueless entry in the static header table.
    ///
    /// Occurs when an indexed header with no accompanying value points to an entry that has no value
    /// of its own --- for example, one of the valueless entries in the static header table.
    public struct IndexedHeaderWithNoValue: NIOHPACKError {
        /// The offending index.
        public let index: Int
    }

    /// An error indicating that an encoded string length exceeds the frame's payload size.
    public struct StringLengthBeyondPayloadSize: NIOHPACKError {
        /// The length supplied.
        public let length: Int

        /// The number of available bytes.
        public let available: Int
    }

    /// An error indicating that decoded string bytes aren't valid UTF-8.
    public struct InvalidUTF8Data: NIOHPACKError {
        /// The offending bytes.
        public let bytes: ByteBuffer
    }

    /// An error indicating that a header's start byte doesn't match any format allowed by HPACK.
    public struct InvalidHeaderStartByte: NIOHPACKError {
        /// The offending byte.
        public let byte: UInt8
    }

    /// An error indicating that a dynamic table size update specified an invalid size.
    public struct InvalidDynamicTableSize: NIOHPACKError {
        /// The offending size.
        public let requestedSize: Int

        /// The maximum size set by the protocol.
        public let allowedSize: Int
    }

    /// An error indicating that a dynamic table size update appeared after the start of a header block.
    ///
    /// Dynamic table size updates are valid only at the start of a header block.
    public struct IllegalDynamicTableSizeChange: NIOHPACKError {}

    /// An error indicating that a header couldn't be added to the dynamic table.
    ///
    /// Usually occurs because the header is larger than the dynamic table's maximum size.
    public struct FailedToAddIndexedHeader<Name: Collection & Sendable, Value: Collection & Sendable>: NIOHPACKError
    where Name.Element == UInt8, Value.Element == UInt8 {
        /// The table size required to add this header to the table.
        public let bytesNeeded: Int

        /// The name of the header that couldn't be written.
        public let name: Name

        /// The value of the header that couldn't be written.
        public let value: Value

        public static func == (
            lhs: NIOHPACKErrors.FailedToAddIndexedHeader<Name, Value>,
            rhs: NIOHPACKErrors.FailedToAddIndexedHeader<Name, Value>
        ) -> Bool {
            guard lhs.bytesNeeded == rhs.bytesNeeded else {
                return false
            }
            return lhs.name.elementsEqual(rhs.name) && lhs.value.elementsEqual(rhs.value)
        }
    }

    /// An error indicating that the decoder ran out of input bytes while decoding.
    public struct InsufficientInput: NIOHPACKError {}

    /// An error indicating that the encoder tried to start a new header block while already encoding one.
    public struct EncoderAlreadyActive: NIOHPACKError {}

    /// An error indicating that the encoder tried to append a header before starting a header block.
    ///
    /// Call `beginEncoding(allocator:)` before appending headers.
    public struct EncoderNotStarted: NIOHPACKError {}

    /// An error indicating that the decoder received an indexed header with index zero.
    public struct ZeroHeaderIndex: NIOHPACKError {
        public init() {}
    }

    /// An error indicating that a decoded header list exceeds the configured maximum header list size.
    public struct MaxHeaderListSizeViolation: NIOHPACKError {
        public init() {}
    }

    /// An error indicating that the decoder received a header field with an empty name.
    public struct EmptyLiteralHeaderFieldName: NIOHPACKError {
        public init() {}
    }

    /// An error indicating that a decoded integer isn't representable by this implementation.
    public struct UnrepresentableInteger: NIOHPACKError {
        public init() {}
    }
}
