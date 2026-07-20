//
//  PortkeyClientTests.swift
//  PortkeyArchiveKit
//
//  Created by İsmail Ata Bayraktutan on 20.07.2026.
//

import XCTest
@testable import PortkeyArchiveKit

final class PortkeyClientTests: XCTestCase {
    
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
}
