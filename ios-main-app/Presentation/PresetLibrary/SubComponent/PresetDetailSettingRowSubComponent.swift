//
//  PresetDetailSettingRowSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// One device in a preset's configuration: its icon, the setting and what
/// it does.
struct PresetDetailSettingRowSubComponent: View {
    let setting: PresetDeviceSetting

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            PresetLibraryElementIconSubComponent(kind: setting.kind, size: .large)

            VStack(alignment: .leading, spacing: 4) {
                Text(setting.title)
                    .font(.presetLibraryBodyEmphasized)

                Text(setting.detail)
                    .font(.presetLibrarySubheadline)
            }
            .foregroundStyle(PresetLibraryColor.textDisabled)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}
