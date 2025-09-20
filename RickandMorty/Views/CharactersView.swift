//
//  CharacterView.swift
//  RickandMorty
//
//  Created by Roy Dimapilis on 9/20/25.
//

import SwiftUI
import Foundation

import SwiftUI
import Foundation

struct CharactersView: View {
    @StateObject private var vm = CharactersVM()
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    
                    TextField("Search characters...", text: $vm.searchText)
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
                    if vm.characters.isEmpty {
                        VStack {
                            ProgressView()
                                .scaleEffect(1.2)
                            Text("Loading characters...")
                                .padding(.top)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        charactersList
                    }
                
                case .loaded:
                    if vm.characters.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "person.3")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            
                            if vm.searchText.isEmpty {
                                Text("No characters found")
                                    .font(.title2)
                                    .bold()
                            } else {
                                Text("No results for '\(vm.searchText)'")
                                    .font(.title2)
                                    .bold()
                                
                                Text("Try searching for a different character name")
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        charactersList
                    }
                
                case .failed(let message):
                    if vm.characters.isEmpty {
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
                        charactersList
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
    
    private var charactersList: some View {
        VStack {
            // List of Characters
            List(vm.characters) { character in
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
                        
                        // Note indicator
                        if ((UserDefaults.standard.string(forKey: "rm_note_\(character.id)")?.isEmpty) == nil) {
                            Image(systemName: "note.text")
                                .foregroundColor(.blue)
                                .font(.caption)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .refreshable {
                Task {
                    await vm.firstLoad()
                }
            }
            
            // Pagination Controls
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
    
    private var currentPage: Int {
        guard let info = vm.info else { return 1 }
        
        let resultsPerPage = 20
        let totalResults = vm.characters.count
        
        // Calculation of basic position
        if info.prev == nil {
            return 1
        } else {
            // Extract page number from next/prev URLs if available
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


