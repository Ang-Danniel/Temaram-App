//
//  AddScheduleView.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import SwiftUI

/// Creates a schedule. `onSave` receives it when the checkmark is tapped;
/// going back discards it.
struct AddScheduleView: View {
    let presets: [PresetModel]
    var onSave: (ScheduleDetail) -> Void

    @State private var detail: ScheduleDetail
    @State private var saveAttempts = 0
    private let isEditingDuration: Bool

    init(
        detail: ScheduleDetail,
        presets: [PresetModel],
        isEditingDuration: Bool = false,
        onSave: @escaping (ScheduleDetail) -> Void
    ) {
        _detail = State(initialValue: detail)
        self.presets = presets
        self.isEditingDuration = isEditingDuration
        self.onSave = onSave
    }

    var body: some View {
        ScheduleFormSubComponent(
            detail: $detail,
            presets: presets,
            isEditingDuration: isEditingDuration,
            saveAttempts: saveAttempts
        ) {
            EmptyView()
        }
        .navigationTitle("Add Schedule")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                ScheduleSaveButton(isComplete: detail.isSavable) {
                    onSave(detail)
                } onIncomplete: {
                    saveAttempts += 1
                }
            }
        }
        .scheduleScreen()
    }
}

/// The checkmark that saves the Add and Edit forms: periwinkle once the
/// form is complete, grey before that.
///
/// It stays tappable while the form is incomplete, so a tap can point the
/// user at the missing fields instead of doing nothing.
struct ScheduleSaveButton: View {
    var isComplete: Bool
    var action: () -> Void
    /// Called instead of `action` when the form is incomplete.
    var onIncomplete: () -> Void

    var body: some View {
        if isComplete {
            Button("Save", systemImage: "checkmark", action: action)
                .buttonStyle(.glassProminent)
                .tint(ScheduleColor.accent)
        } else {
            // Prominent with a grey tint rather than `.glass`: the toolbar
            // already draws a glass circle, so `.glass` shows as a second ring
            // inside it, and no style at all gets the system's blue.
            Button("Save", systemImage: "checkmark", action: onIncomplete)
                .buttonStyle(.glassProminent)
                .tint(ScheduleColor.surfaceInset)
                .accessibilityHint("Shows what still needs filling in")
        }
    }
}

extension ScheduleDetail {
    /// Whether the form has what the API needs: a name and a preset.
    var isSavable: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && !presetId.isEmpty
    }
}

#if DEBUG
#Preview("Add Schedule") {
    NavigationStack {
        AddScheduleView(
            detail: SchedulePreviewData.newDetail(),
            presets: PresetPreviewData.presets,
            onSave: { _ in }
        )
    }
}

#Preview("Add Schedule, saved without a name") {
    @Previewable @State var detail = SchedulePreviewData.newDetail()

    NavigationStack {
        ScheduleFormSubComponent(detail: $detail, presets: PresetPreviewData.presets, saveAttempts: 1) {
            EmptyView()
        }
        .navigationTitle("Add Schedule")
        .navigationBarTitleDisplayMode(.inline)
        .scheduleScreen()
    }
}

#Preview("Add Schedule, duration open") {
    NavigationStack {
        AddScheduleView(
            detail: SchedulePreviewData.details[0],
            presets: PresetPreviewData.presets,
            isEditingDuration: true,
            onSave: { _ in }
        )
    }
}
#endif
