//
//  TemaramControlScenePalette.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Colours the light throws on the room scene: the wall glow, the light
/// falling from the top and the shaded edge of the window sill.
struct TemaramControlScenePalette {
    /// Wall glow from its centre to its edge.
    let wallGlow: [Color]
    let beam: Color
    let sillShade: Color

    /// White (warm) light.
    static let warm = TemaramControlScenePalette(
        wallGlow: RoomControlColor.warmWallGlow,
        beam: RoomControlColor.warmBeam,
        sillShade: RoomControlColor.warmSillShade
    )

    /// Light of a picked colour.
    static func tinted(_ color: Color) -> TemaramControlScenePalette {
        TemaramControlScenePalette(wallGlow: Array(repeating: color, count: 4), beam: color, sillShade: color)
    }
}
