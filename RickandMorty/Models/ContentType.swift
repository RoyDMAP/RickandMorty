//
//  ContentType.swift
//  RickandMorty
//
//  Created by Roy Dimapilis on 9/22/25.
//

import Foundation

enum ContentType: String, CaseIterable {
    case characters = "Characters"
    case episodes = "Episodes"
    case locations = "Locations"
    
    var endpoint: String {
        switch self {
        case .characters:
            return "character"
        case .episodes:
            return "episode"
        case .locations:
            return "location"
        }
    }
    
    var searchPlaceholder: String {
        switch self {
        case .characters:
            return "Search characters..."
        case .episodes:
            return "Search episodes..."
        case .locations:
            return "Search locations..."
        }
    }
}
