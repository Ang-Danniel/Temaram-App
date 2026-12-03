//
//  Baskerville.swift
//  ios-main-app
//
//  Created by Danniel on 27/10/26.
//

import Foundation

/// The Baskerville family that ships with iOS, so no font files are bundled.
///
/// The system family has Regular, SemiBold and Bold (each with an italic) but
/// no Medium, so `.medium` resolves to Regular.
enum Baskerville {
    enum Weight {
        case regular
        case medium
        case semibold
        case bold
    }

    /// PostScript name of the system Baskerville face.
    static func fontName(weight: Weight, italic: Bool) -> String {
        switch (weight, italic) {
        case (.regular, false), (.medium, false): "Baskerville"
        case (.regular, true), (.medium, true): "Baskerville-Italic"
        case (.semibold, false): "Baskerville-SemiBold"
        case (.semibold, true): "Baskerville-SemiBoldItalic"
        case (.bold, false): "Baskerville-Bold"
        case (.bold, true): "Baskerville-BoldItalic"
        }
    }
}
