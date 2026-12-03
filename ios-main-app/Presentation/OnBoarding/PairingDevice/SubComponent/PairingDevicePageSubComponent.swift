//
//  PairingDevicePageSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// A numbered pairing page: the headline stays put, and the content below it
/// fills the remaining height so pages can space their parts with `Spacer`s.
///
/// The content scrolls only when it doesn't fit, for example with large
/// Dynamic Type.
///
/// Pages with text fields pass `isScrollable: false`. Inside a scroll view,
/// focusing a field scrolls it twice: SwiftUI moves it above the keyboard,
/// then UIKit scrolls it again by the bottom safe area once the keyboard lands.
/// Those pages instead lay out to fit, so their content shrinks once as the
/// keyboard rises. At accessibility text sizes they scroll anyway: by then
/// the fields alone no longer fit, which is worse than the double scroll.
struct PairingDevicePageSubComponent<Content: View>: View {
    let title: Text
    var isScrollable = true
    @ViewBuilder let content: () -> Content

    @State private var viewportHeight: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PairingDeviceTitleSubComponent(text: title)
                .padding(.horizontal, 16)

            if isScrollable || dynamicTypeSize.isAccessibilitySize {
                ScrollView {
                    VStack(spacing: 0) {
                        content()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: viewportHeight, alignment: .top)
                }
                .onScrollGeometryChange(for: CGFloat.self) { geometry in
                    geometry.containerSize.height
                } action: { _, height in
                    viewportHeight = height
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
            } else {
                VStack(spacing: 0) {
                    content()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
    }
}

#Preview {
    PairingDevicePageSubComponent(title: Text("Device Discovery")) {
        Spacer()
        Text("Content resting on the bottom edge")
            .foregroundStyle(.white)
            .padding(.bottom, 24)
    }
    .background(PairingDeviceColor.backgroundTop)
}
