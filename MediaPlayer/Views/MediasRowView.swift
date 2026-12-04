//
//  MediasRowView.swift
//  MediaPlayer
//
//  Created by Kevin Chen on 4/12/2026.
//

import SwiftUI

struct MediasRowView: View {
    let media: Media
    
    var body: some View {
        HStack(spacing: 12) {
            media.thumbnail()
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 9))

            VStack(alignment: .leading, spacing: 2) {
                Text(media.title ?? media.originalFilename)
                    .font(.headline)
                    .lineLimit(1)

                Text(media.duration())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
    }
}

#Preview {
    MediasRowView(media: Media.makeTemplateMedia())
        .preferredColorScheme(.dark)
}
