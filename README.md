# PortkeyArchiveKit

[![release](https://img.shields.io/github/v/release/ata-tr53/PortkeyArchiveKit)](https://github.com/ata-tr53/AO3Kit/releases)
[![license](https://img.shields.io/github/license/ata-tr53/PortkeyArchiveKit)](LICENSE)
[![swift-versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fata-tr53%2FPortkeyArchiveKit%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/ata-tr53/PortkeyArchiveKit)
[![platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fata-tr53%2FPortkeyArchiveKit%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/ata-tr53/PortkeyArchiveKit)

A lightweight, strongly-typed Swift SDK for the Portkey Archive API. Built with modern Swift 6 concurrency, it includes built-in rate limiting, automatic retries, and safe error handling for undocumented API quirks.

## Requirements
* iOS 15.0+ / macOS 12.0+ / watchOS 8.0+ / tvOS 15.0+ / visionOS 1.0+
* Swift 6.0+

## Installation

Add the package via Swift Package Manager. In Xcode, go to **File > Add Package Dependencies...** and add your local directory, or declare it in your `Package.swift`:

```swift
dependencies: [
    .package(path: "../PortkeyArchiveKit")
]
```

## Quick Start

Import the module, initialize the client, and fetch data asynchronously. You can optionally inject your own URLSession and User-Agent.

```swift
import PortkeyArchiveKit

// Initialize (defaults to URLSession.shared)
let client = PortkeyClient()

Task {
    do {
        // Fetch a story and its chapters
        let response = try await client.fetchStory(id: 7717)
        let story = response.story
        
        print("Title: \(story.title)")
        print("Author: \(story.author.name)")
        print("Rating: \(story.rating?.rawValue ?? "Unknown")")
        print("Chapters: \(story.computedChapterCount)")
        
    } catch {
        print("Error: \(error.localizedDescription)")
    }
}
```

## Available Endpoints

- `client.fetchStory(id: Int)` - Full story details + HTML chapters.
- `client.fetchStoryMeta(id: Int)` - Story metadata only.
- `client.fetchAuthor(id: Int)` - Author details + metadata for all their stories.
- `client.fetchStoryOembed(id: Int)` - oEmbed link metadata for a story.
