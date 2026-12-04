//
//  MediaView.swift
//  MediaPlayer
//
//  Created by Kevin Chen on 4/12/2026.
//

import SwiftUI
import SwiftData

struct MediaView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var medias: [Media]
    
    var body: some View {
        NavigationStack {
            List {
                // TODO: Make this into folders seperation (folders = playlist?)
                Section {
                    ForEach(medias) { media in
                        MediasRowView(media: media)
                            .listRowSeparator(.hidden)
                    }
                    .onDelete(perform: deleteItems)
                } header: {
                    Text("Template Section")
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
                ToolbarItem {
                    Button(action: addItem) {
                        Label("Add Media", systemImage: "plus")
                    }
                }
            }
            .navigationTitle(Text("Media"))
        }
    }
    
    private func addItem() {
        withAnimation {
            let newItem = Media.makeTemplateMedia()
            modelContext.insert(newItem)
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(medias[index])
            }
        }
    }
}
