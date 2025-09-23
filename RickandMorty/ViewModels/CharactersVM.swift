//
//  CharactersVM.swift
//  RickandMorty
//
//  Created by Roy Dimapilis on 9/20/25.
//

import Foundation
import SwiftUI

enum LoadState: Equatable {
    case idle, loading, loaded, failed(String)
}

@MainActor
final class CharactersVM: ObservableObject {
    @Published var characters: [RMCharacter] = []
    @Published var episodes: [RMEpisode] = []
    @Published var locations: [RMLocation] = []
    @Published var info: Info? = nil
    @Published var state: LoadState = .idle
    @Published var searchText: String = ""
    @Published var selectedContentType: ContentType = .characters
    
    private let api = APIClient()
    private var currentPage: Int = 1
    
    func firstLoad() async {
        await load(page: 1, name: nil)
    }
    
    func applySearch() async {
        currentPage = 1
        await load(page: currentPage, name: searchText.isEmpty ? nil : searchText)
    }
    
    func nextPage() async {
        guard let info = info, info.next != nil else { return }
        currentPage += 1
        await load(page: currentPage, name: searchText.isEmpty ? nil : searchText)
    }
    
    func prevPage() async {
        guard let info = info, info.prev != nil, currentPage > 1 else { return }
        currentPage -= 1
        await load(page: currentPage, name: searchText.isEmpty ? nil : searchText)
    }
    
    func switchContentType(to newType: ContentType) async {
        selectedContentType = newType
        searchText = ""
        currentPage = 1
        await load(page: 1, name: nil)
    }
    
    func load(page: Int, name: String?) async {
        state = .loading
        do {
            switch selectedContentType {
            case .characters:
                let resp = try await api.fetchCharacters(page: page, name: name)
                characters = resp.results
                episodes = []
                locations = []
                info = resp.info
                
            case .episodes:
                let resp = try await api.fetchEpisodes(page: page, name: name)
                episodes = resp.results
                characters = []
                locations = []
                info = resp.info
                
            case .locations:
                let resp = try await api.fetchLocations(page: page, name: name)
                locations = resp.results
                characters = []
                episodes = []
                info = resp.info
            }
            state = .loaded
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
    
    var hasResults: Bool {
        switch selectedContentType {
        case .characters:
            return !characters.isEmpty
        case .episodes:
            return !episodes.isEmpty
        case .locations:
            return !locations.isEmpty
        }
    }
    
    var resultCount: Int {
        switch selectedContentType {
        case .characters:
            return characters.count
        case .episodes:
            return episodes.count
        case .locations:
            return locations.count
        }
    }
}
