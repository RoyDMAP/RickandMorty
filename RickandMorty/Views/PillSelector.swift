//
//  PillSelector.swift
//  RickandMorty
//
//  Created by Roy Dimapilis on 9/22/25.
//

import SwiftUI

struct PillSelector: View {
    @Binding var selectedType: ContentType
    let onSelectionChange: (ContentType) async -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(ContentType.allCases, id: \.self) { type in
                Button(action: {
                    if selectedType != type {
                        Task {
                            await onSelectionChange(type)
                        }
                    }
                }) {
                    Text(type.rawValue)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(selectedType == type ? .white : .primary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(selectedType == type ? Color.blue : Color.clear)
                        )
                }
                .disabled(selectedType == type)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemGray6))
        )
        .animation(.easeInOut(duration: 0.2), value: selectedType)
    }
}
