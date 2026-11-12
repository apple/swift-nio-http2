//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftNIO open source project
//
// Copyright (c) 2019 Apple Inc. and the SwiftNIO project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftNIO project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

/// A simple structure that manages an inbound flow control window.
///
/// For now, this just aims to emit window update frames whenever the flow control window drops below a certain size. It's very naive.
/// We'll worry about the rest of it later.
struct InboundWindowManager {
    private var targetWindowSize: Int32

    /// The last window size we were told about. Used when we get changes to SETTINGS_INITIAL_WINDOW_SIZE.
    private var lastWindowSize: Int?

    /// The number of bytes of buffered frames.
    private var bufferedBytes: Int = 0

    /// The total of the increments we have emitted that have not yet been sent.
    ///
    /// The window sizes we are told about only include an increment once the
    /// WINDOW_UPDATE carrying it is sent, which may be some time after we emit
    /// it (for example while the channel is not writable). Until then the
    /// increment is still credit we have committed to granting, so it counts
    /// towards the effective window size: otherwise each new window size we
    /// are told about would make us grant the same credit again.
    private var unsentIncrement: Int = 0

    /// Whether the inbound window is closed. If this is true then no window size changes will be emitted.
    var closed = false

    init(targetSize: Int32) {
        assert(targetSize <= HTTP2FlowControlWindow.maxSize)
        assert(targetSize >= 0)

        self.targetWindowSize = targetSize
    }

    mutating func newWindowSize(_ newSize: Int) -> Int? {
        // The window size only grows when a WINDOW_UPDATE is sent, so any
        // growth since the last size we were told about is credit we emitted
        // earlier being sent. That credit is now included in `newSize`, so
        // it no longer counts as unsent.
        if let lastWindowSize = self.lastWindowSize, newSize > lastWindowSize {
            self.unsentIncrement = max(0, self.unsentIncrement - (newSize - lastWindowSize))
        }
        self.lastWindowSize = newSize

        // The new size assumes all frames have been delivered to the stream. This isn't necessarily
        // the case so we need to take the size of any buffered frames into account here.
        return self.calculateWindowIncrement(windowSize: newSize + self.bufferedBytes)
    }

    mutating func initialWindowSizeChanged(delta: Int) -> Int? {
        self.targetWindowSize += Int32(delta)

        if let lastWindowSize = self.lastWindowSize {
            // The delta applies to the current window size as well. It is not
            // credit being sent, so account for it before reporting the new
            // size to avoid it being mistaken for a sent increment.
            self.lastWindowSize = lastWindowSize + delta
            return self.newWindowSize(lastWindowSize + delta)
        } else {
            return nil
        }
    }

    mutating func bufferedFrameReceived(size: Int) {
        self.bufferedBytes += size
    }

    mutating func bufferedFrameEmitted(size: Int) -> Int? {
        // Consume the bytes we just emitted.
        self.bufferedBytes -= size
        assert(self.bufferedBytes >= 0)

        guard let lastWindowSize = self.lastWindowSize else {
            return nil
        }

        return self.calculateWindowIncrement(windowSize: lastWindowSize + self.bufferedBytes)
    }

    private mutating func calculateWindowIncrement(windowSize: Int) -> Int? {
        // No point calculating an increment if we're closed.
        if self.closed {
            return nil
        }

        // Increments we have emitted but that have not been sent yet are not
        // included in `windowSize`, but they are credit the peer is about to
        // receive, so they count towards the effective window size.
        let windowSize = windowSize + self.unsentIncrement

        // The simplest case is where newSize >= targetWindowSize. In that case, we do nothing.
        //
        // The next simplest case is where 0 <= newSize < targetWindowSize. In that case,
        // if targetWindowSize >= newSize * 2, we update to full size.
        //
        // The other case is where newSize is negative. This can happen. In those cases, we want to
        // increment by Int32.max or the total distance between newSize and targetWindowSize,
        // whichever is *smaller*. This ensures the result fits into Int32.
        let increment: Int?
        if windowSize >= self.targetWindowSize {
            increment = nil
        } else if windowSize >= 0 {
            let candidate = self.targetWindowSize - Int32(windowSize)
            increment = candidate >= windowSize ? Int(candidate) : nil
        } else {
            // All math in here happens on 64-bit ints to avoid overflow issues.
            let windowSize = Int64(windowSize)
            let targetWindowSize = Int64(self.targetWindowSize)

            increment = Int(min(abs(windowSize) + targetWindowSize, Int64(Int32.max)))
        }

        if let increment {
            self.unsentIncrement += increment
        }
        return increment
    }

}
