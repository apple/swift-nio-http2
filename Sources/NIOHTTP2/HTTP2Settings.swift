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

/// A collection of HTTP/2 settings.
///
/// This is a typealias because we may change this into a custom structure at some stage.
public typealias HTTP2Settings = [HTTP2Setting]

/// An HTTP/2 settings parameter representing either a known or an extension setting.
public struct HTTP2SettingsParameter: Sendable {
    internal let networkRepresentation: UInt16

    /// Creates an extension settings parameter not predefined by SwiftNIO HTTP/2.
    ///
    /// For known parameters, use the predefined static properties on ``HTTP2SettingsParameter``.
    public init(extensionSetting: Int) {
        self.networkRepresentation = UInt16(extensionSetting)
    }

    /// Creates a settings parameter from a 32-bit network representation.
    internal init(fromNetwork value: Int32) {
        self.networkRepresentation = UInt16(value)
    }

    /// Creates a settings parameter from a 16-bit payload value.
    internal init(fromPayload value: UInt16) {
        self.networkRepresentation = value
    }

    /// A helper to initialize the static parameters.
    private init(_ value: UInt16) {
        self.networkRepresentation = value
    }

    /// The maximum size of the header compression table.
    ///
    /// Corresponds to `SETTINGS_HEADER_TABLE_SIZE`.
    public static let headerTableSize = HTTP2SettingsParameter(1)

    /// Controls whether server push is enabled.
    ///
    /// Corresponds to `SETTINGS_ENABLE_PUSH`.
    public static let enablePush = HTTP2SettingsParameter(2)

    /// The maximum number of concurrent streams.
    ///
    /// Corresponds to `SETTINGS_MAX_CONCURRENT_STREAMS`.
    public static let maxConcurrentStreams = HTTP2SettingsParameter(3)

    /// The initial stream-level flow-control window size.
    ///
    /// Corresponds to `SETTINGS_INITIAL_WINDOW_SIZE`.
    public static let initialWindowSize = HTTP2SettingsParameter(4)

    /// The largest frame payload size the sender accepts.
    ///
    /// Corresponds to `SETTINGS_MAX_FRAME_SIZE`.
    public static let maxFrameSize = HTTP2SettingsParameter(5)

    /// The maximum header list size the sender accepts.
    ///
    /// Corresponds to `SETTINGS_MAX_HEADER_LIST_SIZE`.
    public static let maxHeaderListSize = HTTP2SettingsParameter(6)

    /// Controls support for the Extended CONNECT protocol from RFC 8441.
    ///
    /// Corresponds to `SETTINGS_ENABLE_CONNECT_PROTOCOL`.
    public static let enableConnectProtocol = HTTP2SettingsParameter(8)
}

extension HTTP2SettingsParameter: Equatable {}

extension HTTP2SettingsParameter: Hashable {}

/// A single HTTP/2 setting pairing a settings parameter with its value.
///
/// Combines an ``HTTP2SettingsParameter`` with a 32-bit unsigned integer value.
public struct HTTP2Setting: Sendable {
    /// The settings parameter for this setting.
    public var parameter: HTTP2SettingsParameter

    /// The value of the settings parameter, which must fit in a 32-bit unsigned integer.
    public var value: Int {
        get {
            Int(self._value)
        }
        set {
            self._value = UInt32(newValue)
        }
    }

    /// The underlying 32-bit value of the setting.
    ///
    /// Stored internally as `UInt32` and exposed publicly as `Int` through ``value`` to avoid
    /// explicitly sized integer types in public Swift APIs.
    internal var _value: UInt32

    /// Creates an HTTP/2 setting with the specified parameter and value.
    public init(parameter: HTTP2SettingsParameter, value: Int) {
        self.parameter = parameter
        self._value = UInt32(value)
    }
}

extension HTTP2Setting: Equatable {
    public static func == (lhs: HTTP2Setting, rhs: HTTP2Setting) -> Bool {
        lhs.parameter == rhs.parameter && lhs._value == rhs._value
    }
}

extension HTTP2Setting: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.parameter)
        hasher.combine(self._value)
    }
}
