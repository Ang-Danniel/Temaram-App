//
//  AmbiencePlayerDummyData.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//

import Foundation

/// Placeholder content the Ambience Player doesn't read from the domain
/// yet: the alarm and the scenes. Presets and Home Sync rooms come from the
/// use cases; `homeSyncRooms` is only used when none are given (previews).
enum AmbiencePlayerDummyData {
    /// Scenes for testing the window. The Unsplash+ one is last because it
    /// comes with a watermark.
    static let sceneImageURLs: [URL] = [
        "https://images.unsplash.com/vector-1775687234056-816de5b33e34?q=80&w=2050&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D",
        "https://images.unsplash.com/vector-1746092444052-661ae4de13a4?q=80&w=2064&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D",
        "https://plus.unsplash.com/premium_vector-1721494020657-79978645cb6a?q=80&w=987&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D"
    ].compactMap(URL.init(string:))

    /// An SVG scene animated with CSS ("life in the city"), on the dev backend.
    static let animatedSceneURL = URL(
        string: "https://be-dev.littledifferent.natief.com/api/v1/file/9befdd2aacf7e575ef71b08a20b50f4263ef809a623056f06d671b6e3e0e8e8f"
    )!

    static let alarmHour = 6
    static let alarmMinute = 0

    static let homeSyncRooms = [
        HomeSyncRoom(id: "preview-bedroom", name: "Jatayu Bedroom", iconName: "bed.double.fill", lightDeviceCount: 4, audioDeviceCount: 2),
        HomeSyncRoom(id: "preview-toilet", name: "Toilet", iconName: "toilet.fill", lightDeviceCount: 2, audioDeviceCount: 0)
    ]
}
