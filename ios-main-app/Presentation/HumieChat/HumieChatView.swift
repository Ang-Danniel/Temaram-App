//
//  HumieChatView.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

/// The Humie chat sheet.
///
/// The view model is owned by whoever presents the sheet, so the
/// conversation and tokens survive closing and reopening it.
struct HumieChatView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Bindable var viewModel: HumieChatViewModel

    var onTryPreset: ((PresetModel) -> Void)? = nil
    
    var body: some View {
        ZStack {
            HumieChatColor.surfaceBase
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header: Available Token + Close Button
                HumieChatHeaderSubComponent(
                    availableTokens: viewModel.availableTokens,
                    onClose: { dismiss() }
                )
                .padding(.horizontal, 16)
                .padding(.top, 16)
                
                // Main Content Area
                if viewModel.isEmptyState {
                    HumieEmptyChatSubComponent(
                        suggestions: viewModel.defaultSuggestions,
                        onSelectSuggestion: { chip in
                            Task { await viewModel.sendPrompt(chip.title) }
                        }
                    )
                    .transition(.opacity)
                } else {
                    ScrollViewReader { proxy in
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 32) {
                                ForEach(viewModel.messages) { message in
                                    HumieMessageThreadSubComponent(
                                        message: message,
                                        isGeneratingMore: viewModel.generatingMoreMessageID == message.id,
                                        onToggleFavorite: { preset in
                                            viewModel.toggleFavorite(messageID: message.id, presetID: preset.id)
                                        },
                                        onTryPreset: { preset in
                                            onTryPreset?(preset)
                                        },
                                        onGenerateMore: {
                                            Task { await viewModel.generateAnotherPreset(for: message.id) }
                                        }
                                    )
                                    .id(message.id)
                                }
                            }
                            .padding(.top, 16)
                            .padding(.bottom, 24)
                        }
                        .onChange(of: viewModel.messages.count) {
                            scrollToLatest(using: proxy)
                        }
                        // The answer arrives later and adds preset cards, so scroll again.
                        .onChange(of: viewModel.messages.last?.response != nil) {
                            scrollToLatest(using: proxy)
                        }
                    }
                    .transition(.opacity)
                }
                
                // Bottom Input Sheet Panel
                HumieChatInputBarSubComponent(
                    text: $viewModel.inputText,
                    voiceState: viewModel.voiceState,
                    voiceMessage: viewModel.voiceInputMessage,
                    onSubmit: {
                        Task { await viewModel.sendPrompt() }
                    },
                    onSpeakTap: {
                        viewModel.toggleVoiceInput()
                    }
                )
                .animation(.snappy, value: viewModel.voiceState)
            }
        }
        // The chat is always dark, so the glass close button and keyboard match it.
        .environment(\.colorScheme, .dark)
        .task {
            await viewModel.prepareVoiceInput()
        }
        .onDisappear {
            viewModel.stopVoiceInput()
        }
    }

    private func scrollToLatest(using proxy: ScrollViewProxy) {
        guard let lastID = viewModel.messages.last?.id else { return }
        // Reduce Motion jumps to the newest message instead of scrolling to it.
        withAnimation(reduceMotion ? nil : .default) {
            proxy.scrollTo(lastID, anchor: .bottom)
        }
    }
}
#if DEBUG
#Preview {
    HumieChatView(viewModel: HumieChatViewModel(speech: MockSpeechTranscriber()))
}
#endif
