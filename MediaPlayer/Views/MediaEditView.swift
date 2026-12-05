//
//  MediaEditView.swift
//  MediaPlayer
//
//  Created by Kevin Chen on 6/12/2026.
//

import SwiftUI
import SwiftData

struct MediaEditView: View {
    @Environment(\.dismiss) private var dismiss
    let media: Media
    
    @State private var title: String
    
    init(_ media: Media) {
        self.media = media
        _title = State(initialValue: media.title ?? media.originalFilename)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Title", text: $title)
                }
            }
            .navigationTitle(Text("Edit Media"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) {
                        media.title = title
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        MediaView()
            .modelContainer(for: Media.self, inMemory: true)
            .preferredColorScheme(.dark)
    }
}

