//
//  MediasSectionView.swift
//  MediaPlayer
//
//  Created by Kevin Chen on 5/12/2026.
//

import SwiftUI
import SwiftData

struct MediaSectionView: View {
    let title: String
    let medias: [Media]
    let onEdit: (Media) -> Void
    
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        Section {
            ForEach(medias) { media in
                MediaRowView(media: media)
                    .listRowSeparator(.hidden)
                    .contextMenu {
                        // TODO: Preview? Extra metadata?
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            delete(media)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        
                        Button {
                            onEdit(media)
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                    }
            }
            .onDelete { offsets in
                deleteItems(from: medias, at: offsets)
            }
        } header: {
            Text(title)
        }
    }
    
    private func deleteItems(from items: [Media], at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
        }
    }

    private func delete(_ media: Media) {
        withAnimation {
            try? FileManager.default.removeItem(at: media.fileURL)
            modelContext.delete(media)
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
