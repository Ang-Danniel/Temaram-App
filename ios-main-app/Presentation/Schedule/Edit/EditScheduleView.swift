//
//  EditScheduleView.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import SwiftUI

/// Edits a copy of a schedule; `onSave` receives the changes when the
/// checkmark is tapped, so going back discards them.
struct EditScheduleView: View {
    let presets: [PresetModel]
    var onSave: (ScheduleDetail) -> Void
    var onDelete: () -> Void

    @State private var detail: ScheduleDetail
    @State private var isConfirmingDelete = false
    @State private var saveAttempts = 0

    init(
        detail: ScheduleDetail,
        presets: [PresetModel],
        onSave: @escaping (ScheduleDetail) -> Void,
        onDelete: @escaping () -> Void
    ) {
        _detail = State(initialValue: detail)
        self.presets = presets
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        ScheduleFormSubComponent(detail: $detail, presets: presets, saveAttempts: saveAttempts) {
            Button("Delete Schedule", systemImage: "trash.fill", role: .destructive) {
                isConfirmingDelete = true
            }
            .font(.scheduleRowValueEmphasized)
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .tint(.red)
            .confirmationDialog(
                "Delete “\(detail.name)”?",
                isPresented: $isConfirmingDelete,
                titleVisibility: .visible
            ) {
                Button("Delete Schedule", role: .destructive, action: onDelete)
            } message: {
                Text("It won't run again.")
            }
        }
        .navigationTitle("Edit Schedule")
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

#if DEBUG
#Preview("Edit Schedule") {
    NavigationStack {
        EditScheduleView(
            detail: SchedulePreviewData.details[0],
            presets: PresetPreviewData.presets,
            onSave: { _ in },
            onDelete: {}
        )
    }
}
#endif
