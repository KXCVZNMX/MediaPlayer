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
        TabView {
            Tab("Media", systemImage: "play.circle.fill") {
                NavigationStack {
                    MediaView()
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Media.self, inMemory: true)
        .preferredColorScheme(.dark)
}
