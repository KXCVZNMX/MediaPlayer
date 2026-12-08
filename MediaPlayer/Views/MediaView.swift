//
//  MediaView.swift
//  MediaPlayer
//
//  Created by Kevin Chen on 4/12/2026.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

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
    
    @State private var showFileImporter = false
    @State private var showPhotoImporter = false
    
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
                    MediaSectionView(title: "Video", medias: videoMedias) { mediaToEdit = $0 }
                }
                
                if viewState == .onlyAudio {
                    MediaSectionView(title: "Audio", medias: audioMedias) { mediaToEdit = $0 }
                }
            }
        }
        .toolbar {
            ToolbarItem {
                Menu {
                    Button {
                        showFileImporter = true
                    } label: {
                        Label("Import From Files", systemImage: "folder")
                    }
                    
                    Button {
                        // TODO: importPhotos
                    } label: {
                        Label("Import From Photos", systemImage: "photo.on.rectangle")
                    }
                } label: {
                    Label("Import Media", systemImage: "plus")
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
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.audio, .movie],
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                for url in urls { importFile(at: url) }
            case .failure(let error):
                print("Import failed: \(error.localizedDescription)")
            }
        }
    }
    
    private func addItem() {
        withAnimation {
            let newItem = Media.makeTemplateMedia()
            modelContext.insert(newItem)
        }
    }
    
    private func importFile(at url: URL) {
        guard url.startAccessingSecurityScopedResource() else { return }
        let itemUUID = UUID()
        
        let destination = URL.documentsDirectory
            .appending(path: "\(itemUUID.uuidString).\(url.pathExtension)")
        
        do {
            try FileManager.default.copyItem(at: url, to: destination)
            
            let type = try? url.resourceValues(forKeys: [.contentTypeKey]).contentType
            let kind: MediaKind = (type?.conforms(to: .audio) == true) ? .audio : .video
            
            let media = Media(
                id: itemUUID,
                originalFilename: url.lastPathComponent,
                fileExtension: url.pathExtension,
                kind: kind,
                dateAdded: Date.now
            )
            
            modelContext.insert(media)
            
            Task {
                let metadata = await MediaMetadataLoader.load(for: destination, kind: kind)
                media.durationSeconds = metadata.duration
                media.thumbnailData = metadata.thumbnailData
            }
        } catch {
            print("Copy failed: \(error.localizedDescription)")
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
