//
//  Models.swift
//  RickandMorty
//
//  Created by Roy Dimapilis on 9/20/25.
//

import Foundation

// Characters
struct CharactersResponse: Codable {
    let info: Info
    let results: [RMCharacter]
}

struct RMCharacter: Codable, Identifiable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let image: String
    let episode: [String]
}

// Episodes
struct EpisodesResponse: Codable {
    let info: Info
    let results: [RMEpisode]
}

struct RMEpisode: Codable, Identifiable {
    let id: Int
    let name: String
    let airDate: String
    let episode: String
    let characters: [String]
    let url: String
    let created: String
    
    enum CodingKeys: String, CodingKey {
        case id, name, episode, characters, url, created
        case airDate = "air_date"
    }
}

// Location
struct LocationsResponse: Codable {
    let info: Info
    let results: [RMLocation]
}

struct RMLocation: Codable, Identifiable {
    let id: Int
    let name: String
    let type: String
    let dimension: String
    let residents: [String]
    let url: String
    let created: String
}

// Shared info
struct Info: Codable {
    let count: Int
    let pages: Int
    let next: String?
    let prev: String?
}
