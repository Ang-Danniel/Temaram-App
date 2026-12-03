//
//  ScheduleEditorDestinations.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import SwiftUI

extension View {
    /// Pushes Add Schedule while `isAdding` is true and Edit Schedule while
    /// `editing` is set, saving through `helper`. A successful save pops back;
    /// a failure stays on the form and shows the error there.
    ///
    /// Daily Rituals and All Schedule both use this, so they share one helper
    /// and the app's route path is left alone.
    func scheduleEditorDestinations(
        helper: ScheduleHelper,
        isAdding: Binding<Bool>,
        editing: Binding<ScheduleDetail?>
    ) -> some View {
        modifier(
            ScheduleEditorDestinations(
                helper: helper,
                isAdding: isAdding,
                editing: editing
            )
        )
    }
}

private struct ScheduleEditorDestinations: ViewModifier {
    let helper: ScheduleHelper
    @Binding var isAdding: Bool
    @Binding var editing: ScheduleDetail?
    /// A failed save, shown over the form.
    @State private var errorMessage: String?

    func body(content: Content) -> some View {
        content
            .navigationDestination(isPresented: $isAdding) {
                AddScheduleView(
                    detail: .newSchedule(presetID: helper.presets.first?.id ?? ""),
                    presets: helper.presets
                ) { detail in
                    Task {
                        await helper.createSchedule(detail)
                        finish(helper.createScheduleState) { isAdding = false }
                    }
                }
                .scheduleErrorAlert($errorMessage)
            }
            .navigationDestination(item: $editing) { detail in
                EditScheduleView(
                    detail: detail,
                    presets: helper.presets,
                    onSave: { updated in
                        Task {
                            await helper.updateSchedule(updated)
                            finish(helper.updateScheduleState) { editing = nil }
                        }
                    },
                    onDelete: {
                        Task {
                            await helper.deleteSchedule(scheduleId: detail.id)
                            finish(helper.deleteScheduleState) { editing = nil }
                        }
                    }
                )
                .scheduleErrorAlert($errorMessage)
            }
    }

    private func finish(_ state: ScreenState<Void>, pop: () -> Void) {
        if case .failure(let message) = state {
            errorMessage = message
        } else {
            pop()
        }
    }
}

extension View {
    /// An OK alert showing `message` while it is set.
    func scheduleErrorAlert(_ message: Binding<String?>) -> some View {
        alert(
            "Something Went Wrong",
            isPresented: Binding(
                get: { message.wrappedValue != nil },
                set: { if !$0 { message.wrappedValue = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(message.wrappedValue ?? "")
        }
    }
}

extension ScheduleHelper {
    /// Loads a schedule's detail for the Edit screen, or returns nil and
    /// leaves the reason in `detailMessage`.
    func detailForEditing(_ id: Schedule.ID) async -> ScheduleDetail? {
        await fetchScheduleDetail(scheduleId: id)
        return selectedScheduleDetail
    }
}

extension ScheduleDetail {
    /// A blank schedule starting now for an hour, repeating every day.
    static func newSchedule(presetID: String, now: Date = .now) -> ScheduleDetail {
        ScheduleDetail(
            id: UUID().uuidString,
            name: "",
            presetId: presetID,
            startTime: now,
            finishTime: now.addingTimeInterval(3600),
            repeatPattern: "Everyday",
            createdAt: now,
            updatedAt: now
        )
    }
}
