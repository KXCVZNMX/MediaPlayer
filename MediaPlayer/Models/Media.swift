//
//  Media.swift
//  MediaPlayer
//
//  Created by Kevin Chen on 4/12/2026.
//

import Foundation
import SwiftData

enum MediaKind: String, Codable {
    case audio
    case video
}

@Model
final class Media {
    var id: UUID
    var originalFilename: String
    var title: String?
    var kind: MediaKind
    var durationSeconds: Double?
    var thumbnailData: Data?
    var dateAdded: Date
    var isFavorite: Bool = false
    
    init(
        id: UUID,
        originalFilename: String,
        title: String? = nil,
        kind: MediaKind,
        durationSeconds: Double? = nil,
        thumbnailData: Data? = nil,
        dateAdded: Date,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.originalFilename = originalFilename
        self.title = title
        self.kind = kind
        self.durationSeconds = durationSeconds
        self.thumbnailData = thumbnailData
        self.dateAdded = dateAdded
        self.isFavorite = isFavorite
    }
    
    static var templateMedia = Media(
        id: UUID(),
        originalFilename: "Template Media",
        title: "Template Media",
        kind: .video,
        durationSeconds: 3860,
        dateAdded: Date.now
    )
    
    func duration() -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute, .second]
        formatter.zeroFormattingBehavior = .dropLeading

        return formatter.string(from: self.durationSeconds ?? 0) ?? "0:00"
    }
}
