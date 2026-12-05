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
    case onlyAudio
    case onlyVideo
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
    @State private var mediaToEdit: Media?
    
    var videoMedias: [Media] {
        medias.filter { $0.kind == .video }
    }
    
    var audioMedias: [Media] {
        medias.filter { $0.kind == .audio }
    }
    
    var body: some View {
        List {
            if viewState != .empty {
                if viewState == .onlyVideo {
                    MediasSectionView(title: "Video", medias: videoMedias) { mediaToEdit = $0 }
                }
                
                if viewState == .onlyAudio {
                    MediasSectionView(title: "Audio", medias: audioMedias) { mediaToEdit = $0 }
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
        .sheet(item: $mediaToEdit) { media in
            MediaEditView(media)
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
                viewState = .onlyAudio
            } else if mediaCount.audios == 0 {
                viewState = .onlyVideo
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
}

#Preview {
    NavigationStack {
        MediaView()
            .modelContainer(for: Media.self, inMemory: true)
            .preferredColorScheme(.dark)
    }
}
