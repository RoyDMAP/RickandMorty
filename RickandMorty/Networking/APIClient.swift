//
//  APIClient.swift
//  RickandMorty
//
//  Created by Roy Dimapilis on 9/20/25.
//

import Foundation

struct APIClient {
    let baseURL = URL(string: "https://rickandmortyapi.com/api")!
    
    func get(_ path: String, query: [URLQueryItem]? = nil) async throws -> Data {
        var comps = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        comps.queryItems = query
        let url = comps.url!
        let (data, resp) = try await URLSession.shared.data(from: url)
        guard let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return data
    }
    
    // Characters
    func fetchCharacters(page: Int, name: String?) async throws -> CharactersResponse {
        var items: [URLQueryItem] = []
        items.append(URLQueryItem(name: "page", value: String(page)))
        if let name = name, !name.isEmpty {
            items.append(URLQueryItem(name: "name", value: name))
        }
        
        let data = try await get("character", query: items)
        let dec = JSONDecoder()
        return try dec.decode(CharactersResponse.self, from: data)
    }
    
    // Episode
    func fetchEpisodes(page: Int, name: String?) async throws -> EpisodesResponse {
        var items: [URLQueryItem] = []
        items.append(URLQueryItem(name: "page", value: String(page)))
        if let name = name, !name.isEmpty {
            items.append(URLQueryItem(name: "name", value: name))
        }
        
        let data = try await get("episode", query: items)
        let dec = JSONDecoder()
        return try dec.decode(EpisodesResponse.self, from: data)
    }
    
    // Locations
    func fetchLocations(page: Int, name: String?) async throws -> LocationsResponse {
        var items: [URLQueryItem] = []
        items.append(URLQueryItem(name: "page", value: String(page)))
        if let name = name, !name.isEmpty {
            items.append(URLQueryItem(name: "name", value: name))
        }
        
        let data = try await get("location", query: items)
        let dec = JSONDecoder()
        return try dec.decode(LocationsResponse.self, from: data)
    }
}
