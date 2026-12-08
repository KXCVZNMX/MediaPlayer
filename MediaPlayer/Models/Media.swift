//
//  Media.swift
//  MediaPlayer
//
//  Created by Kevin Chen on 4/12/2026.
//

import Foundation
import SwiftData
import UIKit
import SwiftUI
import AVFoundation

enum MediaKind: String, Codable {
    case audio
    case video
}

@Model
final class Media {
    var id: UUID
    var originalFilename: String
    var fileExtension: String
    var title: String?
    var kind: MediaKind
    var durationSeconds: Double?
    var thumbnailData: Data?
    var dateAdded: Date
    var isFavorite: Bool = false
    
    var fileURL: URL {
        URL.documentsDirectory.appending(path: originalFilename)
    }
    
    init(
        id: UUID,
        originalFilename: String,
        fileExtension: String,
        title: String? = nil,
        kind: MediaKind,
        durationSeconds: Double? = nil,
        thumbnailData: Data? = nil,
        dateAdded: Date,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.originalFilename = originalFilename
        self.fileExtension = fileExtension
        self.title = title
        self.kind = kind
        self.durationSeconds = durationSeconds
        self.thumbnailData = thumbnailData
        self.dateAdded = dateAdded
        self.isFavorite = isFavorite
    }
    
    static func makeTemplateMedia() -> Media {
        let imageData = UIImage(named: "preview-media-row-thumbnail")?.jpegData(compressionQuality: 1.0)
        
        return Media(
            id: UUID(),
            originalFilename: "Template Media",
            fileExtension: "mp4",
            title: "Template Media",
            kind: .video,
            durationSeconds: 3860,
            thumbnailData: imageData,
            dateAdded: Date.now
        )
    }
    
    func duration() -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.zeroFormattingBehavior = .dropLeading

        return formatter.string(from: self.durationSeconds ?? 0) ?? "0:00"
    }
    
    func thumbnail() -> Image {
        if kind == .audio {
            return Image(systemName: "headphones")
        }
        
        guard let thumbnailData, let uiImage = UIImage(data: thumbnailData) else {
            return Image(systemName: "photo")
        }

        return Image(uiImage: uiImage)
    }
}

struct MediaMetadata {
    var duration: Double?
    var thumbnailData: Data?
}

enum MediaMetadataLoader {
    static func load(for url: URL, kind: MediaKind) async -> MediaMetadata {
        let asset = AVURLAsset(url: url)
        
        let duration = try? await asset.load(.duration).seconds
        let validDuration = (duration?.isFinite == true) ? duration : nil
        
        var thumbnailData: Data?
        if kind == .video {
            thumbnailData = await makeThumbnail(for: asset, duration: validDuration)
        }
        
        return MediaMetadata(duration: validDuration, thumbnailData: thumbnailData)
    }
    
    private static func makeThumbnail(for asset: AVAsset, duration: Double?) async -> Data? {
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 600, height: 600)
        
        let seconds = min((duration ?? 0) * 0.1, 1.0)
        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        
        do {
            let (cgImage, _) = try await generator.image(at: time)
            return UIImage(cgImage: cgImage).jpegData(compressionQuality: 0.7)
        } catch {
            return nil // Return empty thumbnail if failed
        }
    }
}
