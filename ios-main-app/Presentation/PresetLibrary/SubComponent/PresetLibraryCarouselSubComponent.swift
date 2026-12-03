//
//  PresetLibraryCarouselSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// Recently used presets as a carousel of cards, the centred one full size,
/// with page dots below.
///
/// Tapping the centred card calls `onSelect`; tapping a card beside it
/// scrolls it to the centre.
struct PresetLibraryCarouselSubComponent: View {
    @Bindable var viewModel: PresetLibraryViewModel
    /// Space either side of the centred card, so it sits in the middle.
    let sideMargin: CGFloat
    /// 0 → 1: the page dots and the cards beside the centred one fade and
    /// slide in. The centred card is left to the transition.
    var reveal: CGFloat = 1
    /// A card the transition is drawing in its own layer instead.
    var hiddenPresetID: PresetModel.ID?
    var onSelect: (PresetModel.ID) -> Void = { _ in }
    var onCardFrame: (PresetModel.ID, CGRect) -> Void = { _, _ in }
    var onImageFrame: (PresetModel.ID, CGRect) -> Void = { _, _ in }

    /// Drives the scroll view, kept in step with `viewModel.scrolledID`. A
    /// `scrollPosition(id:)` binding ignores the ID it starts with, which
    /// would open the carousel on the first card instead of the playing one.
    @State private var position = ScrollPosition(idType: PresetModel.ID.self)
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Card width: the 274 pt scene plus 14 pt padding on each side.
    static let cardWidth: CGFloat = 302
    /// Slightly negative: the cards beside the centred one are scaled down,
    /// which opens the visible gap of about 19 pt in the design.
    private static let cardSpacing: CGFloat = -3
    private static let sideCardScale: CGFloat = 0.856

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 16)
                .frame(maxHeight: 62)

            carousel

            Spacer(minLength: 16)

            PresetLibraryPageDotsSubComponent(
                count: viewModel.recentIDs.count,
                currentIndex: viewModel.scrolledIndex
            )
            .opacity(reveal)
            // Reduce Motion: fades in place.
            .offset(y: reduceMotion ? 0 : (1 - reveal) * 20)
            .padding(.bottom, 8)
        }
    }

    private var carousel: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Self.cardSpacing) {
                ForEach(viewModel.recentPresets) { preset in
                    card(preset)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, sideMargin, for: .scrollContent)
        .scrollPosition($position, anchor: .center)
        .onAppear { scroll(to: viewModel.scrolledID) }
        .onChange(of: viewModel.scrolledID) { _, id in scroll(to: id) }
        .onChange(of: position.viewID(type: PresetModel.ID.self)) { _, id in
            if let id, id != viewModel.scrolledID { viewModel.scrolledID = id }
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    private func scroll(to id: PresetModel.ID?) {
        guard let id, position.viewID(type: PresetModel.ID.self) != id else { return }
        position.scrollTo(id: id, anchor: .center)
    }

    private func card(_ preset: PresetModel) -> some View {
        let index = viewModel.recentIDs.firstIndex(of: preset.id) ?? 0
        let isCentred = preset.id == viewModel.scrolledID
        let side: CGFloat = index < viewModel.scrolledIndex ? -1 : 1

        // At most `RecentPresets.limit` cards, so each can run its own web view.
        return PresetLibraryCardSubComponent(
            preset: preset,
            animatesSVG: true,
            onImageFrame: { onImageFrame(preset.id, $0) }
        )
        .onGeometryChange(for: CGRect.self) { geometry in
            geometry.frame(in: .global)
        } action: { frame in
            onCardFrame(preset.id, frame)
        }
        .contentShape(.rect)
        .onTapGesture { onSelect(preset.id) }
        .accessibilityAddTraits(.isButton)
        .scrollTransition(.interactive, axis: .horizontal) { content, phase in
            content.scaleEffect(1 - (1 - Self.sideCardScale) * min(abs(phase.value), 1))
        }
        .offset(x: isCentred || reduceMotion ? 0 : side * (1 - reveal) * 120)
        .opacity(hiddenPresetID == preset.id ? 0 : (isCentred ? 1 : reveal))
    }
}
