//
//  RoomControlStyle.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Text styles for Room Control. Each keeps the design size at the default
/// text size and scales with Dynamic Type.
extension Font {

    /// Card title, e.g. "Light". SF Pro Semibold 17 (`Headline/Regular`).
    static var roomControlCardTitle: Font {
        .scaledSystem(size: 17, weight: .semibold, relativeTo: .headline)
    }

    /// Chosen colour, scent or track next to a card title, slider labels and
    /// scent levels. SF Pro Regular 15 (`Subheadline/Regular`).
    static var roomControlCardDetail: Font {
        .scaledSystem(size: 15, relativeTo: .subheadline)
    }

    /// Device name on the light sheet, e.g. "Philips Hue". Satoshi Bold 17 (`Headline/Emphasized`).
    static var roomControlDeviceName: Font {
        .satoshi(size: 17, weight: .bold, relativeTo: .headline)
    }

    /// Section header on the device list, e.g. "Temaram Device". Satoshi Bold 17 (`Headline/Emphasized`).
    static var roomControlSectionTitle: Font {
        .satoshi(size: 17, weight: .bold, relativeTo: .headline)
    }

    /// Group header inside a section, e.g. "Light Device". Satoshi Medium 17 (`Body/Emphasized`).
    static var roomControlGroupTitle: Font {
        .satoshi(size: 17, weight: .medium, relativeTo: .body)
    }

    /// Device name on a tile. Satoshi Bold 17 (`Headline/Emphasized`).
    static var roomControlTileName: Font {
        .satoshi(size: 17, weight: .bold, relativeTo: .headline)
    }

    /// Device status on a tile, and "+ New Device". Satoshi Regular 13 (`Footnote/Regular`).
    static var roomControlTileStatus: Font {
        .satoshi(size: 13, relativeTo: .footnote)
    }

    /// Symbol inside a tile's icon circle.
    static var roomControlTileIcon: Font {
        .scaledSystem(size: 20, relativeTo: .title3)
    }

    /// Bulb symbol in front of the device name.
    static var roomControlDeviceIcon: Font {
        .scaledSystem(size: 17, weight: .bold, relativeTo: .headline)
    }

    /// Lamp symbol inside a picker handle. Fixed, since the handle has a fixed size.
    static var roomControlHandleIcon: Font {
        .system(size: 16)
    }
}
