//
//  PortkeyClientIntegrationTests.swift
//  PortkeyArchiveKit
//
//  Created by İsmail Ata Bayraktutan on 20.07.2026.
//

import XCTest
@testable import PortkeyArchiveKit

final class PortkeyClientIntegrationTests: XCTestCase {
    
    var client: PortkeyClient!
    
    override func setUp() {
        super.setUp()
        client = PortkeyClient()
    }
    
    override func tearDown() {
        client = nil
        super.tearDown()
    }
    
    // MARK: - Live Author Endpoints
    
    func testFetchAuthor_withValidID_returnsAuthorAndStories() async throws {
        // Arrange
        let targetAuthorID = 14 // E. C. R. Potter
        
        // Act
        let response = try await client.fetchAuthor(id: targetAuthorID)
        
        // Assert
        XCTAssertEqual(response.result, "success")
        XCTAssertEqual(response.author.name, "E. C. R. Potter")
        XCTAssertFalse(response.author.stories.isEmpty, "Author should have an array of stories.")
        
        // Check a known story from this author
        let firstStory = response.author.stories.first { $0.id == 7717 }
        XCTAssertNotNil(firstStory)
        XCTAssertEqual(firstStory?.title, "More Than Meets the Eye")
    }
    
    // MARK: - Live Story Endpoints
    
    func testFetchStoryMeta_withValidID_returnsStoryWithoutChapters() async throws {
        let targetStoryID = 1 // Out of the Shadows and Into the Night
        
        let response = try await client.fetchStoryMeta(id: targetStoryID)
        
        XCTAssertEqual(response.result, "success")
        XCTAssertEqual(response.story.title, "Out of the Shadows and Into the Night")
        XCTAssertEqual(response.story.status, PortkeyStatus.paused)
        XCTAssertNil(response.story.chapters, "The /meta endpoint should not return chapters.")
    }
    
    func testFetchStory_withValidID_returnsStoryWithChapters() async throws {
        let targetStoryID = 1
        
        let response = try await client.fetchStory(id: targetStoryID)
        
        XCTAssertEqual(response.result, "success")
        XCTAssertNotNil(response.story.chapters, "The base /story endpoint should return chapters.")
        XCTAssertEqual(response.story.chapters?.first?.title, "A New Face")
    }
    
    func testFetchStoryOembed_withValidID_returnsOEmbedLink() async throws {
        let targetStoryID = 1
        
        let response = try await client.fetchStoryOembed(id: targetStoryID)
        
        XCTAssertEqual(response.type, "link")
        XCTAssertEqual(response.version, "1.0")
        XCTAssertEqual(response.title, "Out of the Shadows and Into the Night")
    }
    
    // MARK: - Live Error Handling
    
    func testFetchAuthor_withInvalidID_throwsPortkeyError() async {
        let invalidAuthorID = 9999
        
        do {
            _ = try await client.fetchAuthor(id: invalidAuthorID)
            XCTFail("The request should have thrown an error for an invalid ID.")
        } catch let error as PortkeyErrorResponse {
            XCTAssertEqual(error.result, "error")
            XCTAssertFalse(error.error.isEmpty)
            XCTAssertFalse(error.message.isEmpty)
        } catch {
            XCTFail("Threw an unexpected error type: \(error)")
        }
    }
}
