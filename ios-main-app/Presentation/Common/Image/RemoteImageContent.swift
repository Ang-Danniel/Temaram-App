//
//  RemoteImageContent.swift
//  ios-main-app
//
//  Created by Danniel on 23/11/26.
//

import SwiftDraw
import UIKit

/// A downloaded image: a bitmap, or an SVG.
///
/// An SVG keeps its source so `AnimatedSVGView` can play its animation, plus
/// a still frame for places that draw it as a plain image.
nonisolated enum RemoteImageContent: Sendable {
    case bitmap(UIImage)
    case svg(data: Data, still: UIImage)

    /// The image to draw when not animating.
    var still: UIImage {
        switch self {
        case .bitmap(let image): image
        case .svg(_, let still): still
        }
    }

    /// Downloads and decodes `url`. `nil` when the download fails or the
    /// bytes are neither a bitmap nor an SVG.
    @concurrent
    static func fetch(_ url: URL) async -> RemoteImageContent? {
        guard let (data, response) = try? await URLSession.shared.data(from: url) else { return nil }
        return await decode(data, mimeType: response.mimeType)
    }

    /// Off the main actor, so decoding a large image doesn't drop frames.
    @concurrent
    static func decode(_ data: Data, mimeType: String?) async -> RemoteImageContent? {
        if isSVG(data, mimeType: mimeType) {
            // Filters SwiftDraw can't draw (such as noise) are skipped; the rest
            // of the scene still renders.
            guard let svg = SVG(data: data) else { return nil }
            return .svg(data: data, still: svg.rasterize(scale: stillScale))
        }
        guard let image = await UIImage(data: data)?.byPreparingForDisplay() else { return nil }
        return .bitmap(image)
    }

    /// iPhone screens are @3x. Passed explicitly because SwiftDraw would
    /// otherwise read the screen scale on the main thread.
    private static let stillScale: CGFloat = 3

    /// By MIME type, or by the start of the file for servers that send SVGs
    /// as a generic type.
    private static func isSVG(_ data: Data, mimeType: String?) -> Bool {
        if mimeType?.lowercased().hasPrefix("image/svg") == true { return true }
        let head = String(decoding: data.prefix(1024), as: UTF8.self).lowercased()
        return head.contains("<svg")
    }
}
