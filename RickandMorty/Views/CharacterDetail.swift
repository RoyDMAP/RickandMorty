//
//  CharacterDetail.swift
//  RickandMorty
//
//  Created by Roy Dimapilis on 9/20/25.
//

import SwiftUI

struct DetailView: View {
    let character: RMCharacter
    @State private var noteText = ""
    @State private var isEditingNote = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Character Image
                AsyncImage(url: URL(string: character.image)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay {
                            ProgressView()
                        }
                }
                .frame(height: 300)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading, spacing: 16) {
                    // Basic Info
                    Text(character.name)
                        .font(.largeTitle)
                        .bold()
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Status")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(character.status)
                            .font(.body)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Species")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(character.species)
                            .font(.body)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Episodes")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(character.episode.count)")
                            .font(.body)
                    }
                    
                    Divider()
                    
                    // Notes Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Personal Notes")
                                .font(.headline)
                            
                            Spacer()
                            
                            Button(isEditingNote ? "Save" : "Edit") {
                                if isEditingNote {
                                    let key = "rm_note_\(character.id)"
                                    if noteText.isEmpty {
                                        UserDefaults.standard.removeObject(forKey: key)
                                    } else {
                                        UserDefaults.standard.set(noteText, forKey: key)
                                    }
                                }
                                isEditingNote.toggle()
                            }
                            .foregroundColor(.blue)
                        }
                        
                        if isEditingNote {
                            TextField("Add your notes about \(character.name)...", text: $noteText, axis: .vertical)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .lineLimit(4...8)
                        } else {
                            Text(noteText.isEmpty ? "Tap Edit to add notes about this character." : noteText)
                                .foregroundColor(noteText.isEmpty ? .secondary : .primary)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle(character.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            noteText = UserDefaults.standard.string(forKey: "rm_note_\(character.id)") ?? ""
        }
    }
}
