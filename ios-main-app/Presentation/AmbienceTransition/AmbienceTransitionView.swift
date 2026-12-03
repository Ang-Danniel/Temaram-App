//
//  AmbienceTransitionView.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI
import Swinject

/// The Ambience Player and the preset library, joined by one animated
/// transition. Tapping the window opens the library's Recently Used
/// carousel; tapping the centred card, or playing a preset from a folder,
/// returns.
///
/// The scene is the shared object. Forward:
/// 1. The curtains slide out of the window.
/// 2. The window bars lift out through the top.
/// 3. A card takes over the scene in place, exactly over the window. The
///    player fades out around it, then the card glides to the carousel while
///    its white body, the header, the dots and the side cards come in.
///
/// Back plays the same steps in reverse: the library clears, the card
/// glides home and loses its body, the player fades in, and only once the
/// card has landed do the bars come down and the curtains close.
struct AmbienceTransitionView: View {
    @State private var player: AmbiencePlayerViewModel
    @State private var library: PresetLibraryViewModel
    /// The preset playing in the player, so a return trip knows where to land.
    @State private var playingID: PresetModel.ID?

    @State private var images = AmbienceSceneImageStore()
    @State private var geometry = AmbienceTransitionGeometry()

    @AppStorage(AmbienceTransitionPace.storageKey) private var pace = AmbienceTransitionPace.standard
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isShowingLibrary = false
    @State private var isAnimating = false

    // Player side
    @State private var window = AmbienceWindowOpening()
    @State private var playerOpacity: CGFloat = 1

    // Library side
    @State private var reveal: CGFloat = 0
    @State private var hiddenCardID: PresetModel.ID?

    @State private var hero: AmbienceTransitionHero?

    /// Pass view models for previews and tests; otherwise they're made from
    /// the resolved use cases. Nothing loads until the view appears.
    init(player: AmbiencePlayerViewModel? = nil, library: PresetLibraryViewModel? = nil) {
        let player = player ?? AmbiencePlayerViewModel(
            roomsUseCase: container.resolve(GetOrCreateRoomsUseCase.self),
            devicesUseCase: container.resolve(ListDevicesUseCase.self)
        )
        _player = State(initialValue: player)
        _library = State(initialValue: library ?? Self.makeLibrary())
        _playingID = State(initialValue: player.preset?.id)
    }

    var body: some View {
        ZStack {
            PresetLibraryView(
                viewModel: library,
                reveal: reveal,
                hiddenPresetID: hiddenCardID,
                onSelect: close,
                onPlay: playFromFolder,
                onCardFrame: { id, frame in geometry.cards[id] = frame },
                onImageFrame: { id, frame in geometry.images[id] = frame }
            )
            .allowsHitTesting(isShowingLibrary && !isAnimating)
            .accessibilityHidden(!isShowingLibrary)
            // Both screens stay alive; only the one showing plays its SVG
            // scenes, the other draws still frames.
            .environment(\.allowsSVGAnimation, isShowingLibrary)

            AmbiencePlayerView(viewModel: player)
                .environment(\.ambienceWindowOpening, window)
                .environment(\.ambienceWindowTap, open)
                .environment(\.ambienceWindowFrame) { frame in geometry.window = frame }
                .environment(\.allowsSVGAnimation, !isShowingLibrary)
                .opacity(playerOpacity)
                .allowsHitTesting(!isShowingLibrary && !isAnimating)
                .accessibilityHidden(isShowingLibrary)
        }
        .overlay { heroLayer }
        .environment(images)
        .task {
            await loadLibrary()
            await prefetchScenes()
        }
        // "Try" on a Humie card changes the player's preset directly.
        .onChange(of: player.preset?.id) {
            guard let preset = player.preset, preset.id != playingID else { return }
            playingID = preset.id
            library.didPlay(preset)
            library.scrolledID = preset.id
        }
    }

    /// Draws the card in flight above both screens.
    private var heroLayer: some View {
        GeometryReader { proxy in
            if let hero {
                let origin = proxy.frame(in: .global).origin

                PresetLibraryCardSubComponent(preset: hero.preset, chrome: hero.chrome)
                    .frame(width: hero.naturalSize.width, height: hero.naturalSize.height)
                    .scaleEffect(hero.scale, anchor: hero.anchor)
                    .offset(hero.offset)
                    .position(x: hero.position.x - origin.x, y: hero.position.y - origin.y)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: - Forward

    private func open() {
        guard !isAnimating, !isShowingLibrary else { return }
        // Nothing playing, so there's no card to fly the scene to.
        guard let id = playingID, library.recentIDs.contains(id) else { return openWithoutPreset() }
        isAnimating = true
        instantly {
            library.mode = .recent
            library.scrolledID = id
        }

        guard !reduceMotion else { return crossFade(toLibrary: true) }

        // 1. Curtains slide out.
        withAnimation(timed(.easeInOut(duration: 0.45))) {
            window.curtain = 1
        }
        // 2. Bars lift, overlapping the curtains' tail.
        withAnimation(timed(.easeInOut(duration: 0.45).delay(0.3))) {
            window.sash = 1
        } completion: {
            Task { await glideToCard(id) }
        }
    }

    /// 3. The card takes over the scene at the window and glides to the carousel.
    private func glideToCard(_ id: PresetModel.ID) async {
        guard let preset = library.preset(id: id) else { return settle(showingLibrary: false) }
        // The card must show the scene from its first frame.
        await images.load(preset.imageURL)
        guard let card = geometry.cards[id], let image = geometry.images[id] else {
            return settle(showingLibrary: false)
        }
        instantly {
            hero = AmbienceTransitionHero(
                preset: preset,
                window: geometry.window,
                image: image,
                card: card,
                atWindow: true
            )
            window.isSceneHidden = true
            hiddenCardID = id
            isShowingLibrary = true
        }
        // The player clears first, so its title never shows beside the card's.
        withAnimation(timed(.easeOut(duration: 0.2))) {
            playerOpacity = 0
        }
        withAnimation(timed(.spring(duration: 0.75, bounce: 0.1))) {
            hero?.moveToCard()
        } completion: {
            settle(showingLibrary: true)
        }
        // The library comes in only once the player is gone.
        withAnimation(timed(.easeOut(duration: 0.3).delay(0.2))) {
            hero?.chrome = 1
        }
        withAnimation(timed(.spring(duration: 0.6, bounce: 0.1).delay(0.2))) {
            reveal = 1
        }
    }

    /// Opens the library with a cross-fade, on the collection when nothing
    /// has been played yet.
    private func openWithoutPreset() {
        isAnimating = true
        instantly {
            library.mode = library.recentPresets.isEmpty ? .collection : .recent
        }
        crossFade(toLibrary: true)
    }

    // MARK: - Back

    private func close(_ id: PresetModel.ID) {
        guard !isAnimating, isShowingLibrary else { return }
        guard id == library.scrolledID else {
            withAnimation(.smooth) { library.scrolledID = id }
            return
        }
        guard let preset = library.preset(id: id) else { return }
        isAnimating = true
        play(preset)

        guard !reduceMotion else { return crossFade(toLibrary: false) }
        guard let card = geometry.cards[id], let image = geometry.images[id] else {
            return settle(showingLibrary: false)
        }
        instantly {
            hero = AmbienceTransitionHero(
                preset: preset,
                window: geometry.window,
                image: image,
                card: card,
                atWindow: false
            )
            hiddenCardID = id
            window.isSceneHidden = true
        }
        // The library clears first…
        withAnimation(timed(.easeIn(duration: 0.25))) {
            reveal = 0
        }
        withAnimation(timed(.easeOut(duration: 0.25))) {
            hero?.chrome = 0
        }
        // …while the card, one solid object, glides back onto the window.
        withAnimation(timed(.spring(duration: 0.75, bounce: 0.1).delay(0.05))) {
            hero?.moveToWindow()
        } completion: {
            landInWindow()
        }
        // The player returns only after the card's own texts are gone.
        withAnimation(timed(.easeOut(duration: 0.25).delay(0.45))) {
            playerOpacity = 1
        }
    }

    /// Releases the card once it sits on the window, then lowers the bars
    /// and closes the curtains: steps 2 and 1 in reverse.
    private func landInWindow() {
        instantly {
            hero = nil
            hiddenCardID = nil
            window.isSceneHidden = false
            isShowingLibrary = false
        }
        withAnimation(timed(.easeInOut(duration: 0.45))) {
            window.sash = 0
        }
        withAnimation(timed(.easeInOut(duration: 0.45).delay(0.3))) {
            window.curtain = 0
        } completion: {
            settle(showingLibrary: false)
        }
    }

    /// Play from a folder: closes the detail and the list, brings the preset
    /// to the centre of the carousel, then returns to the player from there.
    private func playFromFolder(_ id: PresetModel.ID) {
        guard !isAnimating, isShowingLibrary else { return }
        library.detailPreset = nil
        library.openFolder = nil
        // Puts the preset in the carousel, so the card can fly from there.
        if let preset = library.preset(id: id) { library.didPlay(preset) }
        instantly {
            library.mode = .recent
            library.scrolledID = id
        }
        Task {
            // Lets the sheet and the list leave and the carousel settle and
            // report the card's frame first.
            try? await Task.sleep(for: .milliseconds(700))
            close(id)
        }
    }

    // MARK: - Helpers

    /// Shows `preset` in the player if it isn't already playing. Runs while
    /// the player is hidden, so the window has loaded it by the time it lands.
    private func play(_ preset: PresetModel) {
        guard preset.id != playingID else { return }
        playingID = preset.id
        player.preset = preset
        library.didPlay(preset)
    }

    /// Loads the library, then shows the preset played last time.
    private func loadLibrary() async {
        await library.load()
        if playingID == nil {
            playingID = library.recentPresets.first?.id
        }
        player.showLastPlayed(playingID.flatMap(library.preset(id:)))
        if let playingID { library.scrolledID = playingID }
    }

    /// Reduce Motion: a plain cross-fade, the window staying closed.
    private func crossFade(toLibrary showing: Bool) {
        instantly { window = AmbienceWindowOpening() }
        withAnimation(.easeInOut(duration: 0.3)) {
            playerOpacity = showing ? 0 : 1
            reveal = showing ? 1 : 0
        } completion: {
            settle(showingLibrary: showing)
        }
    }

    /// The resting state on either screen. While the library is up, the
    /// player's window stays open underneath so the return trip lands in it.
    private func settle(showingLibrary showing: Bool) {
        instantly {
            hero = nil
            hiddenCardID = nil
            let isOpen: CGFloat = showing && !reduceMotion ? 1 : 0
            window = AmbienceWindowOpening(curtain: isOpen, sash: isOpen)
            playerOpacity = showing ? 0 : 1
            reveal = showing ? 1 : 0
            isShowingLibrary = showing
            if !showing { library.scrolledID = playingID }
            isAnimating = false
        }
    }

    /// Every step goes through here, so the pace stretches the whole
    /// sequence evenly and the phases keep their overlap.
    private func timed(_ animation: Animation) -> Animation {
        animation.speed(pace.speed)
    }

    private func instantly(_ changes: () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction, changes)
    }

    private func prefetchScenes() async {
        let urls = library.presets.compactMap(\.imageURL)
        await withDiscardingTaskGroup { group in
            for url in urls {
                group.addTask { await images.load(url) }
            }
        }
    }

    // MARK: - Factory

    /// The library built from the resolved use cases.
    private static func makeLibrary() -> PresetLibraryViewModel {
        PresetLibraryViewModel(
            listPresets: container.resolve(ListPresetsUseCase.self)!,
            getPresetDetail: container.resolve(GetPresetDetailUseCase.self)!,
            getFavoriteIDs: container.resolve(GetFavoritePresetIDsUseCase.self)!,
            setFavorite: container.resolve(SetPresetFavoriteUseCase.self)!,
            deletePreset: container.resolve(DeletePresetUseCase.self)!,
            listCollections: container.resolve(ListPresetCollectionsUseCase.self)!,
            createCollection: container.resolve(CreatePresetCollectionUseCase.self)!,
            updateCollection: container.resolve(UpdatePresetCollectionUseCase.self)!,
            deleteCollection: container.resolve(DeletePresetCollectionUseCase.self)!,
            getRecentIDs: container.resolve(GetRecentPresetIDsUseCase.self)!,
            markPlayed: container.resolve(MarkPresetPlayedUseCase.self)!
        )
    }
}

#if DEBUG
#Preview {
    @Previewable @AppStorage(AmbienceTransitionPace.storageKey) var pace = AmbienceTransitionPace.standard

    NavigationStack {
        AmbienceTransitionView(library: PresetPreviewData.libraryViewModel())
    }
    .overlay(alignment: .bottomTrailing) {
        Picker("Pace", selection: $pace) {
            ForEach(AmbienceTransitionPace.allCases) { pace in
                Text(pace.title).tag(pace)
            }
        }
        .padding()
    }
}
#endif
