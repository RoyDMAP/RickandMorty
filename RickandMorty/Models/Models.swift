//
//  Models.swift
//  RickandMorty
//
//  Created by Roy Dimapilis on 9/20/25.
//

import Foundation

struct CharactersResponse: Codable {
    let info: Info
    let results: [RMCharacter]
}

struct Info: Codable {
    let count: Int
    let pages: Int
    let next: String?
    let prev: String?
}

struct RMCharacter: Codable, Identifiable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let image: String
    let episode: [String]
}

