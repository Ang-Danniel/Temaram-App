//
//  ImageLoader.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import SwiftUI
import Observation

@Observable
@MainActor
final class ImageLoader {

    var content: RemoteImageContent?

    @ObservationIgnored
    private var currentTask: Task<Void, Never>?

    @ObservationIgnored
    private var currentURL: String?

    func load(urlString: String) {

        // kalau URL sama, jangan reload
        if currentURL == urlString, content != nil {
            return
        }

        currentURL = urlString
        currentTask?.cancel()

        // cache hit
        if let cached = ImageCache.shared.get(urlString) {
            content = cached
            return
        }

        guard let url = URL(string: urlString) else { return }

        currentTask = Task {
            // Bitmap or SVG, decoded off the main actor.
            guard let loaded = await RemoteImageContent.fetch(url) else { return }

            ImageCache.shared.set(loaded, for: urlString)

            guard !Task.isCancelled else { return }

            content = loaded
        }
    }

    func cancel() {
        currentTask?.cancel()
        currentTask = nil
    }
}
