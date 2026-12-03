//
//  AmbienceSceneImageStore.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Preset scenes decoded once and kept in memory, keyed by URL.
///
/// `RemoteImageView` starts empty for its first frame, even for an image it
/// has cached, so a view created mid-transition would flash its placeholder. Views
/// that read from here draw a loaded scene in their very first frame.
///
/// An SVG scene keeps its source as well as its still frame, so a view can
/// play its animation.
@Observable
final class AmbienceSceneImageStore {
    private(set) var scenes: [URL: RemoteImageContent] = [:]
    @ObservationIgnored private var loads: [URL: Task<Void, Never>] = [:]

    func scene(for url: URL?) -> RemoteImageContent? {
        url.flatMap { scenes[$0] }
    }

    /// Fetches and decodes the scene once; overlapping calls wait for the same load.
    func load(_ url: URL?) async {
        guard let url, scenes[url] == nil else { return }
        if let pending = loads[url] {
            await pending.value
            return
        }
        let load = Task {
            // Bitmap or SVG, decoded off the main actor.
            if let content = await RemoteImageContent.fetch(url) {
                scenes[url] = content
            }
            loads[url] = nil
        }
        loads[url] = load
        await load.value
    }
}
