//
//  PortkeyRateLimiter.swift
//  PortkeyArchiveKit
//
//  Created by İsmail Ata Bayraktutan on 20.07.2026.
//

import Foundation

/// A global actor to ensure we don't overwhelm the Portkey server.
public actor PortkeyRateLimiter {
    public static let shared = PortkeyRateLimiter()
    
    private var lastRequestTime: Date = .distantPast
    private let minimumDelay: TimeInterval
    
    /// Initializes the rate limiter. Defaults to 500ms (max 2 requests per second).
    public init(minimumDelay: TimeInterval = 0.5) {
        self.minimumDelay = minimumDelay
    }
    
    /// Suspends the current task if the minimum delay hasn't passed since the last request.
    public func waitIfNeeded() async throws {
        let now = Date()
        let timeSinceLastRequest = now.timeIntervalSince(lastRequestTime)
        
        if timeSinceLastRequest < minimumDelay {
            let delay = minimumDelay - timeSinceLastRequest
            
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        }
        
        lastRequestTime = Date()
    }
}
