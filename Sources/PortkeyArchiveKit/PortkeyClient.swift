//
//  PortkeyClient.swift
//  PortkeyArchiveKit
//
//  Created by İsmail Ata Bayraktutan on 20.07.2026.
//


import Foundation

public struct PortkeyClient: Sendable {
    private let baseURL = "https://portkey-archive.org/api/v1"
    
    public init() {}

    // MARK: - Public Endpoints
    
    public func fetchStory(id: Int) async throws -> PortkeyStoryResponse {
        try await performRequest(endpoint: "/story/\(id)")
    }
    
    public func fetchStoryMeta(id: Int) async throws -> PortkeyStoryResponse {
        try await performRequest(endpoint: "/story/\(id)/meta")
    }
    
    public func fetchAuthor(id: Int) async throws -> PortkeyAuthorResponse {
        try await performRequest(endpoint: "/author/\(id)")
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
    
    public func transformChapters(from fetchedChapters: [PortkeyChapter]) -> [PortkeyArchiveChapter] {
        fetchedChapters.map { PortkeyArchiveChapter(index: $0.number, title: $0.title, contentHTML: $0.text) }
    }
    
    // MARK: - Private Networking
    
    private func performRequest<T: Codable>(endpoint: String) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        if let apiError = try? JSONDecoder().decode(PortkeyErrorResponse.self, from: data),
           apiError.result == "error" {
            throw apiError
        }
        
        if !(200...299).contains(httpResponse.statusCode) {
            let statusText = HTTPURLResponse.localizedString(forStatusCode: httpResponse.statusCode)
            throw PortkeyErrorResponse(
                result: "error",
                errorMessage: "Server Error \(httpResponse.statusCode): \(statusText.capitalized)"
            )
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return try decoder.decode(T.self, from: data)
    }
}
