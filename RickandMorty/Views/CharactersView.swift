//
//  CharacterView.swift
//  RickandMorty
//
//  Created by Roy Dimapilis on 9/20/25.
//

import SwiftUI
import Foundation

struct CharactersView: View {
    @StateObject private var vm = CharactersVM()
    
    var body: some View {
        NavigationView {
            VStack {
                // Pill Selector
                PillSelector(selectedType: $vm.selectedContentType) { newType in
                    Task {
                        await vm.switchContentType(to: newType)
                    }
                }
                .padding(.horizontal)
                
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField(vm.selectedContentType.searchPlaceholder, text: $vm.searchText) // dynamic placeholder
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .onSubmit {
                            Task {
                                await vm.applySearch()
                            }
                        }
                    
                    if !vm.searchText.isEmpty {
                        Button("Clear") {
                            vm.searchText = ""
                            Task {
                                await vm.applySearch()
                            }
                        }
                        .foregroundColor(.blue)
                    }
                }
                .padding(.horizontal)
                
                // Main Content
                switch vm.state {
                case .idle:
                    Color.clear
                        .onAppear {
                            Task {
                                await vm.firstLoad()
                            }
                        }
                
                case .loading:
                    if !vm.hasResults {
                        VStack {
                            ProgressView()
                                .scaleEffect(1.2)
                            Text("Loading \(vm.selectedContentType.rawValue.lowercased())...") // dynamic loading text
                                .padding(.top)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        contentList 
                    }
                
                case .loaded:
                    if !vm.hasResults {
                        VStack(spacing: 16) {
                            Image(systemName: iconForContentType)
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            
                            if vm.searchText.isEmpty {
                                Text("No \(vm.selectedContentType.rawValue.lowercased()) found") // Dynamic text
                                    .font(.title2)
                                    .bold()
                            } else {
                                Text("No results for '\(vm.searchText)'")
                                    .font(.title2)
                                    .bold()
                                
                                Text("Try searching for a different \(vm.selectedContentType.rawValue.lowercased().dropLast()) name") // Dynamic text
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        contentList 
                    }
                
                case .failed(let message):
                    if !vm.hasResults {
                        VStack(spacing: 16) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 50))
                                .foregroundColor(.orange)
                            
                            Text("Oops!")
                                .font(.title)
                                .bold()
                            
                            Text(message)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)
                            
                            Button("Try Again") {
                                Task {
                                    await vm.firstLoad()
                                }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        contentList
                    }
                }
                
                Spacer()
            }
            .navigationTitle("Rick & Morty")
        }
        .onChange(of: vm.searchText) { _, _ in
            Task {
                try? await Task.sleep(nanoseconds: 500_000_000) // 0.5s debounce
                await vm.applySearch()
            }
        }
    }
    
    private var contentList: some View {
        VStack {
            // List of Items
            List {
                switch vm.selectedContentType {
                case .characters:
                    ForEach(vm.characters) { character in
                        NavigationLink(destination: DetailView(character: character)) {
                            HStack {
                                AsyncImage(url: URL(string: character.image)) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.3))
                                }
                                .frame(width: 60, height: 60)
                                .clipShape(Circle())
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(character.name)
                                        .font(.headline)
                                        .lineLimit(1)
                                    
                                    Text("\(character.species) • \(character.status)")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                            
                                if !CharacterNotes.load(for: character.id).isEmpty {
                                    Image(systemName: "note.text")
                                        .foregroundColor(.blue)
                                        .font(.caption)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    
                case .episodes:
                    ForEach(vm.episodes) { episode in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(episode.name)
                                        .font(.headline)
                                        .lineLimit(2)
                                    
                                    Text(episode.episode)
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(8)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(formatDate(episode.airDate))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    
                                    Text("\(episode.characters.count) characters")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    
                case .locations:
                    ForEach(vm.locations) { location in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(location.name)
                                        .font(.headline)
                                        .lineLimit(2)
                                    
                                    HStack(spacing: 8) {
                                        Text(location.type)
                                            .font(.caption)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.green)
                                            .cornerRadius(4)
                                        
                                        Text(location.dimension)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 2) {
                                    Image(systemName: "person.2")
                                        .foregroundColor(.secondary)
                                        .font(.caption)
                                    
                                    Text("\(location.residents.count)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .refreshable {
                Task {
                    await vm.firstLoad()
                }
            }
            
            // Pagination
            HStack {
                Button("Previous") {
                    Task {
                        await vm.prevPage()
                    }
                }
                .disabled(vm.info?.prev == nil || vm.state == .loading)
                
                Spacer()
                
                if vm.state == .loading {
                    ProgressView()
                        .scaleEffect(0.8)
                } else {
                    Text("Page \(currentPage)")
                        .font(.headline)
                }
                
                Spacer()
                
                Button("Next") {
                    Task {
                        await vm.nextPage()
                    }
                }
                .disabled(vm.info?.next == nil || vm.state == .loading)
            }
            .padding()
        }
    }
    
    // Helper computed property
    private var iconForContentType: String {
        switch vm.selectedContentType {
        case .characters:
            return "person.3"
        case .episodes:
            return "tv"
        case .locations:
            return "globe"
        }
    }
    
    // Helper function for formatting episode dates
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        
        if let date = formatter.date(from: dateString) {
            formatter.dateFormat = "MMM d, yyyy"
            return formatter.string(from: date)
        }
        
        return dateString
    }
    
    private var currentPage: Int {
        guard let info = vm.info else { return 1 }
        
        let resultsPerPage = 20
        let totalResults = vm.resultCount
        
        // Calculation of basic position
        if info.prev == nil {
            return 1
        } else {
            
            if let nextURL = info.next,
               let components = URLComponents(string: nextURL),
               let pageQuery = components.queryItems?.first(where: { $0.name == "page" }),
               let pageString = pageQuery.value,
               let nextPageNum = Int(pageString) {
                return nextPageNum - 1
            }
            
            // Fallback calculation
            return max(1, (info.count - totalResults) / resultsPerPage + 1)
        }
    }
}

#Preview {
    CharactersView()
}
