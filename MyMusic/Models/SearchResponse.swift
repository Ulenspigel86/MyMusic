//
//  SearchResponse.swift
//  MyMusic
//
//  Created by Артем Иванов on 05.01.2025.
//  Copyright © 2025 Артем Иванов. All rights reserved.

import Foundation

struct SearchResponse: Decodable {
    var resultCount: Int
    var results: [Track]
}

struct Track: Decodable {
    var trackName: String
    var collectionName: String?
    var artistName: String
    var artworkUrl100: String?
    var previewUrl: String?
}
