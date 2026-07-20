//
//  PortkeyStoryResponse.swift
//  PortkeyArchiveKit
//
//  Created by İsmail Ata Bayraktutan on 20.07.2026.
//


import Foundation

// MARK: - Responses

public struct PortkeyStoryResponse: Codable, Sendable {
    public let result: String
    public let story: PortkeyFanFiction
}

public struct PortkeyAuthorResponse: Codable, Sendable {
    public let result: String
    public let author: PortkeyAuthorDetail
}

public struct PortkeyErrorResponse: Codable, Error, LocalizedError, Sendable {
    public let result: String
    public let errorMessage: String
    
    enum CodingKeys: String, CodingKey {
        case result
        case errorMessage = "error"
    }
    
    public var errorDescription: String? { errorMessage }
}

// MARK: - Core Entities

public struct PortkeyAuthorDetail: Codable, Sendable {
    public let id: Int
    public let name: String
    public let stories: [PortkeyFanFiction]
}

public struct PortkeyFanFiction: Codable, Sendable {
    public let id: Int
    public let author: PortkeyAuthor
    public let title: String
    public let chapterCount: Int?
    public let wordCount: Int?
    public let publishDate: Date?
    public let updateDate: Date?
    public let rating: String?
    public let genres: [String]?
    public let pairing: String?
    public let canon: String?
    public let status: String
    public let summary: String?
    public let formats: PortkeyFormats
    public let chapters: [PortkeyChapter]?
    
    enum CodingKeys: String, CodingKey {
        case id, author, title, rating, genres, pairing, canon, status, summary, formats, chapters
        case chapterCount = "chapter_count"
        case wordCount = "word_count"
        case publishDate = "publish_date"
        case updateDate = "update_date"
    }
    
    public var computedChapterCount: Int {
        chapterCount ?? chapters?.count ?? 0
    }
}

public struct PortkeyChapter: Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: UUID
    public let number: Int
    public let title: String
    public let text: String
    public let automatedImport: Int
    public let knownBroken: Int

    enum CodingKeys: String, CodingKey {
        case number, title, text
        case automatedImport = "automated_import"
        case knownBroken = "known_broken"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        number = try container.decode(Int.self, forKey: .number)
        title = try container.decode(String.self, forKey: .title)
        text = try container.decodeIfPresent(String.self, forKey: .text) ?? "" // Handle optional text defensively
        automatedImport = try container.decodeIfPresent(Int.self, forKey: .automatedImport) ?? 0
        knownBroken = try container.decodeIfPresent(Int.self, forKey: .knownBroken) ?? 0
        id = UUID()
    }
}

public struct PortkeyAuthor: Codable, Sendable {
    public let id: Int
    public let name: String
}

public struct PortkeyFormats: Codable, Sendable {
    public let json: String
    public let html: String
    public let epub: String
    public let mobi: String
}

public struct PortkeyArchiveChapter: Identifiable, Sendable {
    public let id = UUID()
    public let index: Int
    public let title: String
    public let contentHTML: String
    
    public init(index: Int, title: String, contentHTML: String) {
        self.index = index
        self.title = title
        self.contentHTML = contentHTML
    }
}
