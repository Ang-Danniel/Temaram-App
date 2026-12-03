//
//  HumieChatInputBarSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//


//
//  HumieChatInputBarSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 13/11/26.
//

import SwiftUI

struct HumieChatInputBarSubComponent: View {
    @Binding var text: String
    var voiceState: MicState = .idle
    var voiceMessage: String? = nil
    let onSubmit: () -> Void
    let onSpeakTap: () -> Void
    
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                // Vertical, so a long prompt wraps onto new lines instead of
                // scrolling sideways; past five lines it scrolls inside.
                TextField(
                    "",
                    text: $text,
                    prompt: Text("Reading Book Before Sleep")
                        .foregroundStyle(HumieChatColor.textDisabled),
                    axis: .vertical
                )
                .lineLimit(1...5)
                .font(.humieInput)
                .foregroundStyle(HumieChatColor.textDefault)
                .tint(HumieChatColor.textPrimary)
                .focused($isInputFocused)
                .submitLabel(.send)
                .onSubmit(handleSubmit)
                // The transcript is written into the field while listening, so typing would be overwritten.
                .disabled(isVoiceSessionActive)

                if let voiceMessage {
                    Text(voiceMessage)
                        .font(.humieVoiceMessage)
                        .foregroundStyle(HumieChatColor.warning)
                        .transition(.opacity)
                }
            }

            HStack(spacing: 12) {
                Spacer()
                if isShowingClearButton {
                    clearButton
                        .transition(.opacity)
                }
                actionButton
            }
            .animation(.snappy, value: isShowingClearButton)
        }
        .padding(.horizontal, 16)
        .padding(.top, 35)
        .padding(.bottom, isInputFocused ? 12 : 18)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: 28,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: 28,
                style: .continuous
            )
            .fill(HumieChatColor.surfaceInset)
            .ignoresSafeArea(edges: .bottom)
        )
    }

    /// Stop while listening, Speak while the field is empty, otherwise Send.
    @ViewBuilder
    private var actionButton: some View {
        if isVoiceSessionActive {
            stopButton
        } else if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            Button(action: onSpeakTap) {
                HumiePillLabelSubComponent(title: "Speak") {
                    if voiceState == .preparing {
                        ProgressView()
                            .controlSize(.mini)
                            .tint(HumieChatColor.textOnLight)
                    } else {
                        Image(systemName: "waveform")
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(!isSpeakAvailable)
            .opacity(isSpeakAvailable ? 1 : 0.5)
        } else {
            Button(action: handleSubmit) {
                HumiePillLabelSubComponent(
                    title: "Send",
                    systemImage: "arrow.up",
                    foreground: HumieChatColor.textInverse,
                    background: HumieChatColor.primary
                )
            }
            .buttonStyle(.plain)
        }
    }

    /// Empties the prompt; shown beside Send while there's text to clear.
    private var clearButton: some View {
        Button {
            text = ""
        } label: {
            Image(systemName: "xmark")
                .font(.humiePillIcon)
                .foregroundStyle(HumieChatColor.textDefault)
                .frame(width: 32, height: 32)
                .background(Circle().fill(HumieChatColor.borderDefault))
                // Keeps a comfortable tap target without growing the circle.
                .contentShape(.circle.inset(by: -6))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Clear prompt")
    }

    /// The field has text, and the microphone isn't writing into it.
    private var isShowingClearButton: Bool {
        !text.isEmpty && !isVoiceSessionActive
    }

    private var stopButton: some View {
        Button(action: onSpeakTap) {
            HumiePillLabelSubComponent(
                title: stopButtonTitle,
                foreground: .white,
                background: HumieChatColor.stop
            ) {
                if voiceState == .listening {
                    Image(systemName: "stop.fill")
                        .symbolEffect(.pulse, options: .repeating)
                } else {
                    ProgressView()
                        .controlSize(.mini)
                        .tint(.white)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(voiceState != .listening)
        .accessibilityLabel(voiceState == .listening ? "Stop listening" : "Starting microphone")
    }

    private var stopButtonTitle: String {
        switch voiceState {
        case .starting: "Starting…"
        case .stopping: "Finishing…"
        default: "Stop"
        }
    }
    
    /// Starting, listening, or finishing the last words.
    private var isVoiceSessionActive: Bool {
        switch voiceState {
        case .starting, .listening, .stopping: true
        default: false
        }
    }
    
    /// Speak can't do anything while the model loads or when the language isn't supported.
    private var isSpeakAvailable: Bool {
        switch voiceState {
        case .preparing, .unsupported: false
        default: true
        }
    }
    
    private func handleSubmit() {
        isInputFocused = false
        onSubmit()
    }
}
