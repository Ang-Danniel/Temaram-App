//
//  HumiePillLabelSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// The 32-point pill used by Try, Speak, Send and Stop: a symbol (or a
/// spinner) and a short label.
struct HumiePillLabelSubComponent<Icon: View>: View {
    let title: String
    var foreground: Color = HumieChatColor.textOnLight
    var background: Color = HumieChatColor.lightButton
    @ViewBuilder let icon: Icon

    var body: some View {
        HStack(spacing: 8) {
            icon
                .font(.humiePillIcon)
            Text(title)
                .font(.humiePillLabel)
        }
        .foregroundStyle(foreground)
        .padding(.horizontal, 12)
        .frame(minHeight: 32)
        .background(Capsule().fill(background))
        // Keeps a comfortable tap target without growing the pill.
        .contentShape(.capsule.inset(by: -6))
    }
}

extension HumiePillLabelSubComponent where Icon == Image {
    init(
        title: String,
        systemImage: String,
        foreground: Color = HumieChatColor.textOnLight,
        background: Color = HumieChatColor.lightButton
    ) {
        self.title = title
        self.foreground = foreground
        self.background = background
        self.icon = Image(systemName: systemImage)
    }
}

#Preview {
    HStack {
        HumiePillLabelSubComponent(title: "Speak", systemImage: "waveform")
        HumiePillLabelSubComponent(title: "Try", systemImage: "play.fill")
    }
    .padding()
    .background(HumieChatColor.surfaceBase)
}
