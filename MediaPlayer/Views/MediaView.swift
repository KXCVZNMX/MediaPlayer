//
//  MediaView.swift
//  MediaPlayer
//
//  Created by Kevin Chen on 4/12/2026.
//

import SwiftUI
import SwiftData

private enum ViewState {
    case loading
    case empty
    case noAudio
    case noVideo
    case normal
}

private struct MediaCount: Equatable {
    let videos: Int
    let audios: Int
    
    func count() -> Int {
        return videos + audios
    }
}

struct MediaView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var medias: [Media]
    
    @State private var viewState: ViewState = .empty
    
    var videoMedias: [Media] {
        medias.filter { $0.kind == .video }
    }
    
    var audioMedias: [Media] {
        medias.filter { $0.kind == .audio }
    }
    
    var body: some View {
        List {
            if viewState != .empty {
                if viewState != .noVideo {
                    Section {
                        ForEach(videoMedias) { media in
                            MediasRowView(media: media)
                                .listRowSeparator(.hidden)
                        }
                        .onDelete(perform: deleteItems)
                    } header: {
                        Text("Video")
                    }
                }
                
                if viewState != .noAudio {
                    Section {
                        ForEach(audioMedias) { media in
                            MediasRowView(media: media)
                                .listRowSeparator(.hidden)
                        }
                        .onDelete(perform: deleteItems)
                    } header: {
                        Text("Audio")
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
            ToolbarItem {
                Button(action: addItem) {
                    Label("Add Media", systemImage: "plus")
                }
            }
        }
        .navigationTitle(Text("Media"))
        .overlay {
            if viewState == .empty {
                ContentUnavailableView {
                    Label("No Media Yet", systemImage: "questionmark.video")
                } description: {
                    Text("Newly added media will be listed here")
                }
            }
        }
        .onChange(
            of: MediaCount(
                videos: videoMedias.count,
                audios: audioMedias.count
            ),
            initial: true
        ) {
            let mediaCount = MediaCount(
                videos: videoMedias.count,
                audios: audioMedias.count
            )
            
            if mediaCount.count() == 0 {
                viewState = .empty
            } else if mediaCount.videos == 0 {
                viewState = .noVideo
            } else if mediaCount.audios == 0 {
                viewState = .noAudio
            } else {
                viewState = .normal
            }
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

#Preview {
    NavigationStack {
        MediaView()
            .modelContainer(for: Media.self, inMemory: true)
            .preferredColorScheme(.dark)
    }
}
