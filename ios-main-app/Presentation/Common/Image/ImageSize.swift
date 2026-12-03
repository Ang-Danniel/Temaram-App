//
//  ImageSize.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//


import SwiftUI

enum ImageSize {
    case square(side: CGFloat = 120)
    case full(height: CGFloat = 200)
    case banner
    case custom(width: CGFloat?, height: CGFloat, contentMode: ContentMode = .fill)

    var height: CGFloat? {
        switch self {
        case .square(let side):
            return side
        case .full(let height):
            return height
        case .banner:
            return 150
        case .custom(_, let height, _):
            return height
        }
    }

    var width: CGFloat? {
        switch self {
        case .square(let side):
            return side
        case .custom(let width, _, _):
            return width
        case .full, .banner:
            return nil // mengisi lebar container
        }
    }

    var contentMode: ContentMode {
        switch self {
        case .custom(_, _, let mode):
            return mode
        default:
            return .fill
        }
    }
}