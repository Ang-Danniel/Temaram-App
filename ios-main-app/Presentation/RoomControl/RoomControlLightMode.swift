//
//  RoomControlLightMode.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

/// Tabs of the light sheet: a white temperature or any colour.
enum RoomControlLightMode: CaseIterable, Identifiable {
    case white
    case color

    var id: Self { self }

    var title: String {
        switch self {
        case .white: "White"
        case .color: "Color"
        }
    }
}
