//
//  Lora.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

/// PostScript names for Lora, the design system's display (serif) family.
///
/// - Note: The files live in `Resources/Fonts` and are listed under `UIAppFonts` in `Info.plist`.
enum Lora {
    enum Weight {
        case regular
        case medium
        case semibold
        case bold
    }

    static func fontName(weight: Weight, italic: Bool) -> String {
        switch (weight, italic) {
        case (.regular, false): "Lora-Regular"
        case (.regular, true): "Lora-Italic"
        case (.medium, false): "Lora-Medium"
        case (.medium, true): "Lora-MediumItalic"
        case (.semibold, false): "Lora-SemiBold"
        case (.semibold, true): "Lora-SemiBoldItalic"
        case (.bold, false): "Lora-Bold"
        case (.bold, true): "Lora-BoldItalic"
        }
    }
}
