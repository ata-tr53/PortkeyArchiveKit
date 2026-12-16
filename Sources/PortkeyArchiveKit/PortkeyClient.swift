//
//  PortkeyClient.swift
//  PortkeyArchiveKit
//
//  Created by İsmail Ata Bayraktutan on 20.07.2026.
//


import Foundation

public struct PortkeyClient: Sendable {
    private let baseURL = "https://portkey-archive.org"
    private let session: URLSession
    private let userAgent: String
    
    public init(
        session: URLSession = .shared,
        userAgent: String = "PortkeyKit/2.0 (Compatible; iOS/macOS)"
    ) {
        self.session = session
        self.userAgent = userAgent
    }

    // MARK: - Public Endpoints
    
    public func fetchStory(id: Int) async throws -> PortkeyStoryResponse {
        try await performRequest(path: "/api/v1/story/\(id)/")
    }
    
    public func fetchStoryMeta(id: Int) async throws -> PortkeyStoryResponse {
        try await performRequest(path: "/api/v1/story/\(id)/meta/")
    }
    
    public func fetchAuthor(id: Int) async throws -> PortkeyAuthorResponse {
        try await performRequest(path: "/api/v1/author/\(id)/")
    }
    
    public func fetchStoryOembed(id: Int) async throws -> PortkeyOEmbedResponse {
        try await performRequest(path: "/oembed/story/\(id)/")
    }
    
    // MARK: - Helpers

    public func extractFicID(from url: URL) -> Int? {
        let components = url.path.split(separator: "/")
        guard let storyIndex = components.firstIndex(of: "story"),
              storyIndex + 1 < components.count else {
            return nil
        }
        return Int(components[storyIndex + 1])
    }
    
    public func extractChapterTitles(from fetchedChapters: [PortkeyChapter]) -> [Int : String] {
        Dictionary(uniqueKeysWithValues: fetchedChapters.map { ($0.number, $0.title) })
    }
    
    // MARK: - Private Networking
    
    private func performRequest<T: Codable>(path: String, maxRetries: Int = 3) async throws -> T {
        var attempt = 0
        
        while true {
            attempt += 1
            
            do {
                // Pass through the global rate limiter BEFORE making the request
                try await PortkeyRateLimiter.shared.waitIfNeeded()
                
                guard let url = URL(string: "\(baseURL)\(path)") else {
                    throw URLError(.badURL)
                }
                
                var request = URLRequest(url: url)
                request.setValue(self.userAgent, forHTTPHeaderField: "User-Agent")
                request.setValue("application/json", forHTTPHeaderField: "Accept")
                
                let (data, response) = try await session.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                
                let isSuccessStatus = (200...299).contains(httpResponse.statusCode)
                
                if let apiError = try? JSONDecoder().decode(PortkeyErrorResponse.self, from: data),
                   apiError.result == "error" || !isSuccessStatus {
                    throw apiError
                }
                
                if !isSuccessStatus {
                    let statusText = HTTPURLResponse.localizedString(forStatusCode: httpResponse.statusCode)
                    throw PortkeyErrorResponse(
                        result: "error",
                        error: "HTTP_\(httpResponse.statusCode)",
                        message: "Server Error \(httpResponse.statusCode): \(statusText.capitalized)"
                    )
                }
                
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .secondsSince1970
                return try decoder.decode(T.self, from: data)
                
            } catch {
                if shouldRetry(for: error, currentAttempt: attempt, maxRetries: maxRetries) {
                    let backoffDelay = UInt64(attempt) * 1_000_000_000
                    try await Task.sleep(nanoseconds: backoffDelay)
                    continue
                } else {
                    throw error
                }
            }
        }
    }
    
    // MARK: - Retry Logic
    
    private func shouldRetry(for error: Error, currentAttempt: Int, maxRetries: Int) -> Bool {
        guard currentAttempt < maxRetries else { return false }
        
        // Only retry 5xx Server Errors, not logical 4xx errors like STORY_NOT_FOUND
        if let portkeyError = error as? PortkeyErrorResponse {
            return portkeyError.error.hasPrefix("HTTP_5")
        }
        
        // Retry on general networking errors (timeouts, dropped connections)
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .timedOut, .networkConnectionLost, .cannotFindHost, .cannotConnectToHost:
                return true
            default:
                return false
            }
        }
        
        return false
    }
    
    static func isPortkeyArchive(url: URL) -> Bool {
        if let host = url.host?.lowercased() {
            return host == "portkey-archive.org" || host.hasSuffix(".portkey-archive.org")
        }
        return url.absoluteString.contains("portkey-archive.org")
    }
}
