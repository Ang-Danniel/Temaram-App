//
//  Satoshi.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

/// PostScript names for Satoshi, the design system's body (sans) family.
///
/// - Note: The files live in `Resources/Fonts` and are listed under `UIAppFonts` in `Info.plist`.
enum Satoshi {
    enum Weight {
        case regular
        case medium
        case bold
    }

    static func fontName(weight: Weight) -> String {
        switch weight {
        case .regular: "Satoshi-Regular"
        case .medium: "Satoshi-Medium"
        case .bold: "Satoshi-Bold"
        }
    }
}
