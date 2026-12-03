//
//  Font+TextStyles.swift
//  ios-main-app
//
//  Created by Danniel on 27/10/26.
//

import SwiftUI

/// App text styles. Add new styles here instead of setting sizes in views,
/// and keep each one relative to a system text style so it scales with
/// Dynamic Type.
extension Font {
    /// Baskerville at `size`, scaling with Dynamic Type like `style`.
    static func baskerville(
        size: CGFloat,
        weight: Baskerville.Weight = .regular,
        italic: Bool = false,
        relativeTo style: TextStyle = .body
    ) -> Font {
        .custom(Baskerville.fontName(weight: weight, italic: italic), size: size, relativeTo: style)
    }

    /// System font at `size` at the default text size, scaling with Dynamic Type like `style`.
    ///
    /// Keeps a design's exact point size at the default setting while still
    /// following the user's text size. Pick the `style` whose default size is
    /// closest to `size`, so the font grows at the same rate as its neighbours.
    static func scaledSystem(
        size: CGFloat,
        weight: Weight = .regular,
        design: Design = .default,
        relativeTo style: TextStyle = .body
    ) -> Font {
        .system(style, design: design, weight: weight)
            .scaled(by: size / style.defaultPointSize)
    }

    /// Serif page title, e.g. the welcome carousel headlines.
    /// Display (serif) text from the design system. Scales with Dynamic Type relative to `style`.
    static func lora(
        size: CGFloat,
        weight: Lora.Weight = .regular,
        italic: Bool = false,
        relativeTo style: TextStyle = .body
    ) -> Font {
        .custom(Lora.fontName(weight: weight, italic: italic), size: size, relativeTo: style)
    }

    /// Body (sans) text from the design system. Scales with Dynamic Type relative to `style`.
    static func satoshi(
        size: CGFloat,
        weight: Satoshi.Weight = .regular,
        relativeTo style: TextStyle = .body
    ) -> Font {
        .custom(Satoshi.fontName(weight: weight), size: size, relativeTo: style)
    }

    static var displayTitle: Font {
        .baskerville(size: 23, relativeTo: .title2)
    }
}

private extension Font.TextStyle {
    /// Point size of the style at the default (Large) text size.
    var defaultPointSize: CGFloat {
        switch self {
        case .largeTitle: 34
        case .title: 28
        case .title2: 22
        case .title3: 20
        case .headline: 17
        case .subheadline: 15
        case .body: 17
        case .callout: 16
        case .footnote: 13
        case .caption: 12
        case .caption2: 11
        default: 17
        }
    }
}
