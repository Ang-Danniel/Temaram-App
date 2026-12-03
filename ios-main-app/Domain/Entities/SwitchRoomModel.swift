//
//  SwitchRoomModel.swift
//  ios-main-app
//
//  Created by Danniel on 17/11/26.
//


//
//  SwitchRoomModel.swift
//  ld-swiftui-ios
//
//  Created by Nazwa Sapta Pradana on 24/10/26.
//

import Foundation

struct SwitchRoomModel: Identifiable {
    let id = UUID()
    let iconName: String
    let title: String
    let subtitle: String
    var isSelected: Bool
    let isToggleMode: Bool
}
