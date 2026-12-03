//
//  HumieChatHeaderSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

/// Token balance on the left, a Liquid Glass close button on the right.
struct HumieChatHeaderSubComponent: View {
    let availableTokens: Int
    let onClose: () -> Void

    var body: some View {
        HStack {
            Text(HumieChatFormatter.formatTokenLabel(availableTokens))
                .font(.humieTokenLabel)
                .lineLimit(1)
                // A pill beside the close button, like a toolbar item.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(HumieChatColor.textDefault)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(Capsule().fill(HumieChatColor.surfaceInset))

            Spacer()

            Button("Close", systemImage: "xmark", action: onClose)
                .labelStyle(.iconOnly)
                .font(.title3)
                .foregroundStyle(HumieChatColor.textDefault)
                .frame(width: 50, height: 50)
                .glassEffect(.regular.interactive(), in: .circle)
                .buttonStyle(.plain)
        }
    }
}

#Preview {
    HumieChatHeaderSubComponent(availableTokens: 20, onClose: {})
        .padding()
        .background(HumieChatColor.surfaceBase)
}
