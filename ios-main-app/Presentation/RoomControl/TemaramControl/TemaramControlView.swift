//
//  TemaramControlView.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Temaram Control: the Temaram device's light, scent and audio over a view of the
/// room it lights. The light's colour is picked on a sheet over the same room.
struct TemaramControlView: View {

    @State private var logic = TemaramControlViewModel()
    @State private var topInset: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Where the first card starts, from the top of the screen, as in the design.
    private static let cardsTop: CGFloat = 388

    var body: some View {
        ZStack(alignment: .bottom) {
            if logic.isLightSheetPresented {
                lightSheet
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
                    .zIndex(1)
            } else {
                cards
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea(edges: .bottom)
        .background {
            TemaramControlSceneSubComponent(
                imageURL: logic.sceneImageURL,
                palette: logic.scenePalette,
                glow: logic.sceneGlow
            )
                .ignoresSafeArea()
                .animation(.snappy, value: logic.sceneGlow)
        }
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { topInset = $0 }
        .navigationTitle(logic.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(logic.isLightSheetPresented)
        .toolbar {
            if logic.isLightSheetPresented {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Back", systemImage: "chevron.left") {
                        logic.closeLightSheet()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Cards

    private var cards: some View {
        ScrollView {
            VStack(spacing: 16) {
                TemaramControlElementCardSubComponent(
                    title: "Light",
                    detail: logic.lightPicker.colorName,
                    isOn: $logic.isLightOn,
                    onDetailTap: { logic.openLightSheet() }
                ) {
                    RoomControlLevelSliderSubComponent(
                        title: "Brightness",
                        value: $logic.brightness,
                        fillColor: logic.lightColor
                    )
                }

                TemaramControlElementCardSubComponent(
                    title: "Scent",
                    detail: logic.scentName,
                    isOn: $logic.isScentOn
                ) {
                    TemaramControlScentIntensityPickerSubComponent(selection: $logic.scentIntensity)
                }

                TemaramControlElementCardSubComponent(
                    title: "Audio",
                    detail: logic.audioTrackName,
                    isOn: $logic.isAudioOn
                ) {
                    RoomControlLevelSliderSubComponent(
                        title: "Volume",
                        value: $logic.volume,
                        fillColor: RoomControlColor.volumeFill
                    )
                }
            }
            .padding(.horizontal, 16)
            // The scene is anchored to the top of the screen, so line the cards up with it there too.
            .padding(.top, max(0, Self.cardsTop - topInset))
            .padding(.bottom, 32)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }

    // MARK: - Light Sheet

    private var lightSheet: some View {
        RoomControlLightSheetSubComponent(
            mode: $logic.lightPicker.mode,
            deviceName: logic.lightDeviceName,
            lightColor: logic.lightColor,
            lightColorName: logic.lightPicker.colorName,
            swatches: logic.lightPicker.swatches,
            whiteHandle: logic.lightPicker.whiteHandle,
            colorHandle: logic.lightPicker.colorHandle,
            onWhiteDrag: { logic.moveWhiteHandle(to: $0) },
            onColorDrag: { logic.moveColorHandle(to: $0) },
            onSwatchTap: { logic.selectSwatch($0) },
            onDismiss: { logic.closeLightSheet() }
        )
    }
}

#Preview {
    NavigationStack {
        TemaramControlView()
    }
}
