//
//  ContentView.swift
//  MediaPlayer
//
//  Created by Kevin Chen on 4/12/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var medias: [Media]

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(medias) { media in
                    NavigationLink {
                        Text("idk")
                    } label: {
                        Text("idk")
                    }
                }
                .onDelete(perform: deleteItems)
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
        } detail: {
            Text("Select a Media")
        }
    }

    private func addItem() {
        withAnimation {
            let newItem = Media(id: UUID(), originalFilename: "Temp", kind: .audio, dateAdded: Date.now)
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

#Preview {
    ContentView()
        .modelContainer(for: Media.self, inMemory: true)
        .preferredColorScheme(.dark)
}
