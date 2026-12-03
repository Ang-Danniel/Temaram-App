//
//  PresetLibrarySceneImageSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// A preset's scene from `url`, filling its frame and cropped the way the
/// player's window crops it, so a card and the window show the same picture.
///
/// Reads from `AmbienceSceneImageStore`, so a scene that has loaded once is
/// drawn in the very first frame of a new view. An SVG scene plays its
/// animation when `animatesSVG` is on.
struct PresetLibrarySceneImageSubComponent: View {
    let url: URL?
    var animatesSVG = false

    @Environment(AmbienceSceneImageStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let scene = store.scene(for: url)

        PresetLibraryColor.sky
            .overlay {
                if let scene {
                    RemoteImageContentView(content: scene, contentMode: .fill, animatesSVG: animatesSVG)
                        .transition(.opacity)
                }
            }
            .clipped()
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.4), value: scene != nil)
            .task(id: url) { await store.load(url) }
            .accessibilityHidden(true)
    }
}

#Preview {
    PresetLibrarySceneImageSubComponent(url: AmbiencePlayerDummyData.sceneImageURLs.first)
        .frame(width: 274, height: 446)
        .environment(AmbienceSceneImageStore())
}

#Preview("Animated SVG") {
    PresetLibrarySceneImageSubComponent(url: AmbiencePlayerDummyData.animatedSceneURL, animatesSVG: true)
        .frame(width: 274, height: 446)
        .environment(AmbienceSceneImageStore())
}
