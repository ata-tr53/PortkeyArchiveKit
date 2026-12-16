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

public struct PortkeyOEmbedResponse: Codable, Equatable, Sendable {
    public let type: String
    public let version: String
    public let title: String
    public let authorName: String
    public let authorURL: URL
    public let providerName: String
    public let providerURL: URL

    enum CodingKeys: String, CodingKey {
        case type, version, title
        case authorName = "author_name"
        case authorURL = "author_url"
        case providerName = "provider_name"
        case providerURL = "provider_url"
    }
}

public struct PortkeyErrorResponse: Codable, Error, LocalizedError, Equatable, Sendable {
    public let result: String?
    public let error: String
    public let message: String

    public init(result: String? = "error", error: String, message: String) {
        self.result = result
        self.error = error
        self.message = message
    }

    public var errorDescription: String? { message }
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
    
    public let rating: PortkeyRating?
    public let genres: [PortkeyGenre]?
    public let pairing: PortkeyPairing?
    public let canon: PortkeyCanon?
    public let status: PortkeyStatus
    
    public let summary: String?
    public let formats: PortkeyFormats?
    public let takedownReason: String?
    public let chapters: [PortkeyChapter]?
    
    enum CodingKeys: String, CodingKey {
        case id, author, title, rating, genres, pairing, canon, status, summary, formats, chapters
        case chapterCount = "chapter_count"
        case wordCount = "word_count"
        case publishDate = "publish_date"
        case updateDate = "update_date"
        case takedownReason = "takedown_reason"
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        author = try container.decode(PortkeyAuthor.self, forKey: .author)
        title = try container.decode(String.self, forKey: .title)
        chapterCount = try container.decodeIfPresent(Int.self, forKey: .chapterCount)
        wordCount = try container.decodeIfPresent(Int.self, forKey: .wordCount)
        publishDate = try container.decodeIfPresent(Date.self, forKey: .publishDate)
        updateDate = try container.decodeIfPresent(Date.self, forKey: .updateDate)
        rating = try container.decodeIfPresent(PortkeyRating.self, forKey: .rating)
        
        if let rawGenres = try container.decodeIfPresent([String].self, forKey: .genres) {
            genres = rawGenres.compactMap(PortkeyGenre.init(rawValue:))
        } else {
            genres = nil
        }
        
        if let rawPairing = try container.decodeIfPresent(String.self, forKey: .pairing) {
            pairing = PortkeyPairing(rawValue: rawPairing)
        } else {
            pairing = nil
        }
        
        if let rawCanon = try container.decodeIfPresent(String.self, forKey: .canon) {
            canon = PortkeyCanon(rawValue: rawCanon)
        } else {
            canon = nil
        }
        
        status = try container.decode(PortkeyStatus.self, forKey: .status)
        summary = try container.decodeIfPresent(String.self, forKey: .summary)
        formats = try container.decodeIfPresent(PortkeyFormats.self, forKey: .formats)
        takedownReason = try container.decodeIfPresent(String.self, forKey: .takedownReason)
        chapters = try container.decodeIfPresent([PortkeyChapter].self, forKey: .chapters)
    }
    
    public var computedChapterCount: Int {
        chapterCount ?? chapters?.count ?? 0
    }
    
    public var isTakenDown: Bool {
        takedownReason != nil
    }
}

public struct PortkeyChapter: Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: UUID
    public let number: Int
    public let title: String
    public let text: String
    public let automatedImport: Int
    public let knownBroken: Int
    public let textSource: PortkeyTextSource?

    enum CodingKeys: String, CodingKey {
        case number, title, text
        case automatedImport = "automated_import"
        case knownBroken = "known_broken"
        case textSource = "text_source"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        number = try container.decode(Int.self, forKey: .number)
        title = try container.decode(String.self, forKey: .title)
        text = try container.decodeIfPresent(String.self, forKey: .text) ?? "" // Handle optional text defensively
        automatedImport = try container.decodeIfPresent(Int.self, forKey: .automatedImport) ?? 0
        knownBroken = try container.decodeIfPresent(Int.self, forKey: .knownBroken) ?? 0
        textSource = try container.decodeIfPresent(PortkeyTextSource.self, forKey: .textSource)
        id = UUID()
    }
}

public struct PortkeyAuthor: Codable, Equatable, Sendable {
    public let id: Int
    public let name: String
}

public struct PortkeyFormats: Codable, Equatable, Sendable {
    public let json: String?
    public let html: String?
    public let epub: String?
    public let text: String?
}


// MARK: - Portkey Archive Enums

public enum PortkeyStatus: String, Codable, Sendable, CaseIterable {
    case completed = "completed"
    case inProgress = "in_progress"
    case paused = "paused"
    case abandoned = "abandoned"
}

public enum PortkeyTextSource: String, Codable, Sendable, CaseIterable {
    case ownCrawl = "own_crawl"
    case wayback = "wayback"
    case legacyRead = "legacy_read"
    case agreedRead = "agreed_read"
    case communityDump = "community_dump"
    case crossPosted = "cross_posted"
}

public enum PortkeyRating: String, Codable, Sendable, CaseIterable {
    case g = "G"
    case pg = "PG"
    case pg13 = "PG13"
    case r = "R"
    case nc17 = "NC17"
}

public enum PortkeyPairing: String, Codable, Sendable, CaseIterable {
    case harmony = "Harry & Hermione"
    case dracoGinny = "Draco & Ginny"
    case jily = "Lily & James"
    case ronLuna = "Ron & Luna"
}

public enum PortkeyCanon: String, Codable, Sendable, CaseIterable {
    case books1to4 = "Books 1 - 4"
    case books1to5 = "Books 1 - 5"
    case books1to6 = "Books 1 - 6"
    case books1to7 = "Books 1 - 7"
}

public enum PortkeyGenre: String, Codable, Sendable, CaseIterable {
    case romance = "Romance"
    case angst = "Angst"
    case drama = "Drama"
    case humor = "Humor"
    case actionAdventure = "Action & Adventure"
    case mystery = "Mystery"
    case suspense = "Suspense"
    case horror = "Horror"
}
