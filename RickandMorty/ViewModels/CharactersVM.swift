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
    @Published var info: Info? = nil
    @Published var state: LoadState = .idle
    @Published var searchText: String = ""
    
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
        currentPage += 1
        await load(page: currentPage, name: searchText.isEmpty ? nil : searchText)
    }
    
    func load(page: Int, name: String?) async {
        state = .loading
        do {
            let resp = try await api.fetchCharacters(page: page, name: name)
            characters = resp.results
            info = resp.info
            state = .loaded
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
