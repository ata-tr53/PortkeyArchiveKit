//
//  PortkeyClientTests.swift
//  PortkeyArchiveKit
//
//  Created by İsmail Ata Bayraktutan on 20.07.2026.
//

import XCTest
@testable import PortkeyArchiveKit

final class PortkeyClientTests: XCTestCase {
    
    private func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return decoder
    }
    
    func testExtractFicID_withValidURL_returnsCorrectID() {
        let client = PortkeyClient()
        let testURL = URL(string: "https://portkey-archive.org/story/7717/chapter/1")!
        
        let extractedID = client.extractFicID(from: testURL)
        
        XCTAssertEqual(extractedID, 7717, "The client should extract 7717 from the URL.")
    }
    
    func testExtractFicID_withInvalidURL_returnsNil() {
        let client = PortkeyClient()
        let testURL = URL(string: "https://portkey-archive.org/author/14")!
        
        let extractedID = client.extractFicID(from: testURL)
        
        XCTAssertNil(extractedID, "The client should return nil if 'story' is not in the URL path.")
    }
    
    func testDecodeStoryWithChapters_matchesOpenAPISpec() throws {
        let json = """
        {
          "result": "success",
          "story": {
            "id": 7717,
            "author": { "id": 14, "name": "E. C. R. Potter" },
            "title": "More Than Meets the Eye",
            "chapter_count": 1,
            "word_count": 4200,
            "publish_date": 1100000000,
            "update_date": 1100086400,
            "rating": "PG13",
            "genres": ["Romance", "Unlisted Genre"],
            "pairing": "Harry & Hermione",
            "canon": "Books 1 - 5",
            "status": "abandoned",
            "summary": null,
            "formats": {
              "json": "/api/v1/story/7717/",
              "html": "/story/7717/html",
              "epub": "/story/7717/epub",
              "text": "/story/7717/text"
            },
            "chapters": [
              {
                "number": 1,
                "title": "Chapter 1",
                "automated_import": 0,
                "known_broken": 1,
                "text_source": "wayback",
                "text": "<p>Hello</p>"
              }
            ]
          }
        }
        """
        
        let response = try makeDecoder().decode(PortkeyStoryResponse.self, from: Data(json.utf8))
        
        XCTAssertEqual(response.result, "success")
        XCTAssertEqual(response.story.status, .abandoned)
        XCTAssertNil(response.story.summary)
        XCTAssertEqual(response.story.genres, [.romance])
        XCTAssertEqual(response.story.formats?.text, "/story/7717/text")
        XCTAssertFalse(response.story.isTakenDown)
        XCTAssertEqual(response.story.chapters?.first?.textSource, .wayback)
        XCTAssertEqual(response.story.chapters?.first?.knownBroken, 1)
    }
    
    func testDecodeTakenDownStory_withoutFormatsOrChapters() throws {
        let json = """
        {
          "result": "success",
          "story": {
            "id": 42,
            "author": { "id": 1, "name": "Author" },
            "title": "Removed Story",
            "chapter_count": 3,
            "word_count": 10000,
            "publish_date": 1100000000,
            "update_date": 1100086400,
            "rating": "PG",
            "genres": ["Drama"],
            "pairing": "Unknown Pairing",
            "canon": "Unknown Canon",
            "status": "completed",
            "summary": "Taken down.",
            "takedown_reason": "Author requested removal."
          }
        }
        """
        
        let response = try makeDecoder().decode(PortkeyStoryResponse.self, from: Data(json.utf8))
        
        XCTAssertNil(response.story.formats)
        XCTAssertNil(response.story.chapters)
        XCTAssertNil(response.story.pairing)
        XCTAssertNil(response.story.canon)
        XCTAssertTrue(response.story.isTakenDown)
        XCTAssertEqual(response.story.takedownReason, "Author requested removal.")
    }
    
    func testDecodeOEmbedResponse() throws {
        let json = """
        {
          "type": "link",
          "version": "1.0",
          "title": "More Than Meets the Eye",
          "author_name": "E. C. R. Potter",
          "author_url": "https://portkey-archive.org/author/14",
          "provider_name": "Portkey Archive",
          "provider_url": "https://portkey-archive.org"
        }
        """
        
        let oembed = try makeDecoder().decode(PortkeyOEmbedResponse.self, from: Data(json.utf8))
        
        XCTAssertEqual(oembed.type, "link")
        XCTAssertEqual(oembed.version, "1.0")
        XCTAssertEqual(oembed.authorName, "E. C. R. Potter")
        XCTAssertEqual(oembed.authorURL, URL(string: "https://portkey-archive.org/author/14"))
    }
    
    func testDecodeErrorResponses_withAndWithoutResultWrapper() throws {
        let apiErrorJSON = """
        {
          "result": "error",
          "error": "STORY_NOT_FOUND",
          "message": "No such story"
        }
        """
        let oembedErrorJSON = """
        {
          "error": "STORY_NOT_FOUND",
          "message": "No such story"
        }
        """
        
        let apiError = try makeDecoder().decode(PortkeyErrorResponse.self, from: Data(apiErrorJSON.utf8))
        let oembedError = try makeDecoder().decode(PortkeyErrorResponse.self, from: Data(oembedErrorJSON.utf8))
        
        XCTAssertEqual(apiError.result, "error")
        XCTAssertEqual(apiError.error, "STORY_NOT_FOUND")
        XCTAssertEqual(apiError.message, "No such story")
        XCTAssertEqual(apiError.errorDescription, "No such story")
        
        XCTAssertNil(oembedError.result)
        XCTAssertEqual(oembedError.error, "STORY_NOT_FOUND")
        XCTAssertEqual(oembedError.message, "No such story")
    }
}
