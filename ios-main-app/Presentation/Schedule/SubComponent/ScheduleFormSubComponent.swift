//
//  ScheduleFormSubComponent.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import SwiftUI

/// The Add and Edit Schedule form: a time wheel, a Repeat card and a card
/// for the ritual's name, preset and duration.
///
/// - Generics:
///   - `Footer`: content under the cards, e.g. Edit's Delete button.
struct ScheduleFormSubComponent<Footer: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// At accessibility text sizes each row puts its value under its label,
    /// so neither is broken mid-word in a narrow column.
    private var isStackingRows: Bool {
        dynamicTypeSize.isAccessibilitySize
    }

    /// The schedule being edited.
    @Binding var detail: ScheduleDetail

    /// Presets the schedule can play.
    let presets: [PresetModel]

    /// Content under the cards.
    @ViewBuilder var footer: Footer

    /// How many times the user tried to save while the form was incomplete.
    /// From the first try on, empty required fields are highlighted; each
    /// try also shakes the card and focuses the first empty field.
    let saveAttempts: Int

    @FocusState private var isNameFocused: Bool

    /// Whether the duration wheels are open.
    @State private var isEditingDuration: Bool
    @State private var isShowingPresetSheet = false

    init(
        detail: Binding<ScheduleDetail>,
        presets: [PresetModel],
        isEditingDuration: Bool = false,
        saveAttempts: Int = 0,
        @ViewBuilder footer: () -> Footer
    ) {
        _detail = detail
        self.presets = presets
        _isEditingDuration = State(initialValue: isEditingDuration)
        self.saveAttempts = saveAttempts
        self.footer = footer()
    }

    // MARK: - Bindings

    /// `detail.finishTime` as a duration from the start time.
    private var durationBinding: Binding<Duration> {
        Binding<Duration>(
            get: {
                let seconds = ScheduleFormatter.calculateDuration(from: detail.startTime, to: detail.finishTime)
                return ScheduleFormatter.duration(from: seconds)
            },
            set: { newDuration in
                let seconds = ScheduleFormatter.seconds(from: newDuration)
                detail.finishTime = ScheduleFormatter.calculateFinishTime(from: detail.startTime, duration: seconds)
            }
        )
    }

    /// `detail.repeatPattern` as calendar weekday numbers.
    private var weekdaysBinding: Binding<Set<Int>> {
        Binding<Set<Int>>(
            get: { ScheduleFormatter.weekdays(from: detail.repeatPattern) },
            set: { detail.repeatPattern = ScheduleFormatter.repeatPattern(from: $0) }
        )
    }

    /// Keeps the duration when the start time moves.
    private var startTimeBinding: Binding<Date> {
        Binding<Date>(
            get: { detail.startTime },
            set: { newStart in
                let seconds = ScheduleFormatter.calculateDuration(from: detail.startTime, to: detail.finishTime)
                detail.startTime = newStart
                detail.finishTime = ScheduleFormatter.calculateFinishTime(from: newStart, duration: seconds)
            }
        )
    }

    private var selectedPresetName: String? {
        presets.first { $0.id == detail.presetId }?.title
    }

    // MARK: - Validation

    private var isNameMissing: Bool {
        saveAttempts > 0 && detail.name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var isPresetMissing: Bool {
        saveAttempts > 0 && detail.presetId.isEmpty
    }

    /// What still needs filling in before the schedule can be saved, read
    /// out to VoiceOver after a save attempt.
    private var missingFieldsMessage: String? {
        switch (isNameMissing, isPresetMissing) {
        case (true, true): String(localized: "Add a ritual name and pick a preset to save this schedule.")
        case (true, false): String(localized: "Add a ritual name to save this schedule.")
        case (false, true): String(localized: "Pick a preset to save this schedule.")
        case (false, false): nil
        }
    }

    // MARK: - Body

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 12) {
                    DatePicker("Time", selection: startTimeBinding, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .frame(maxWidth: .infinity)

                    repeatCard

                    detailsCard
                        .keyframeAnimator(initialValue: 0.0, trigger: saveAttempts) { card, offset in
                            card.offset(x: reduceMotion ? 0 : offset)
                        } keyframes: { _ in
                            KeyframeTrack {
                                LinearKeyframe(-8, duration: 0.06)
                                LinearKeyframe(8, duration: 0.08)
                                LinearKeyframe(-5, duration: 0.08)
                                LinearKeyframe(3, duration: 0.07)
                                LinearKeyframe(0, duration: 0.06)
                            }
                        }
                        .id(Self.detailsCardID)

                    footer
                        .padding(.top, 12)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .animation(.snappy, value: missingFieldsMessage)
            .sensoryFeedback(.error, trigger: saveAttempts)
            .onChange(of: saveAttempts) {
                pointAtMissingFields(proxy: proxy)
            }
            .onChange(of: isEditingDuration) { _, isOpen in
                guard isOpen else { return }
                withAnimation(.easeInOut(duration: 0.3).delay(0.15)) {
                    proxy.scrollTo(Self.durationPickerID, anchor: .bottom)
                }
            }
        }
        .sheet(isPresented: $isShowingPresetSheet) {
            presetSheet
        }
    }

    private static var durationPickerID: String { "durationPicker" }
    private static var detailsCardID: String { "detailsCard" }

    /// After a save attempt on an incomplete form: focuses the empty name
    /// field, or scrolls the card into view, and reads out what's missing.
    private func pointAtMissingFields(proxy: ScrollViewProxy) {
        if isNameMissing {
            isNameFocused = true
        } else {
            withAnimation(reduceMotion ? .none : .easeInOut(duration: 0.3)) {
                proxy.scrollTo(Self.detailsCardID, anchor: .center)
            }
        }
        if let missingFieldsMessage {
            AccessibilityNotification.Announcement(missingFieldsMessage).post()
        }
    }

    // MARK: - Cards

    private var repeatCard: some View {
        VStack(spacing: 0) {
            row {
                Text("Repeat")
                    .font(.scheduleRowLabelMedium)
                    .foregroundStyle(ScheduleColor.textDefault)
            } value: {
                Text(ScheduleFormatter.displayRepeatSummary(weekdays: detail.repeatPattern))
                    .font(.scheduleRowValueEmphasized)
                    .foregroundStyle(ScheduleColor.textSubtle)
                    .contentTransition(.opacity)
            }

            WeekdayPicker(selection: weekdaysBinding)
                .padding(.horizontal, 16)
                .frame(minHeight: 52)
                .overlay(alignment: .top) { separator.padding(.horizontal, 24) }
        }
        .scheduleCard()
        .animation(.snappy, value: detail.repeatPattern)
    }

    private var detailsCard: some View {
        VStack(spacing: 0) {
            row {
                rowLabel("Ritual Name", isMissing: isNameMissing)
            } value: {
                TextField("Ritual Name", text: $detail.name, prompt: ritualNamePrompt)
                    .font(.scheduleRowValue)
                    .foregroundStyle(ScheduleColor.textSubtle)
                    .multilineTextAlignment(isStackingRows ? .leading : .trailing)
                    .submitLabel(.done)
                    .focused($isNameFocused)
            }

            if isNameMissing {
                fieldMessage("Name your ritual to save it.")
            }

            Button {
                isShowingPresetSheet = true
            } label: {
                row {
                    rowLabel("Preset", isMissing: isPresetMissing)
                } value: {
                    HStack(spacing: 4) {
                        Text(selectedPresetName ?? String(localized: "Select Preset"))
                            .foregroundStyle(presetValueColor)
                            .lineLimit(1)
                        Image(systemName: "chevron.right")
                            .foregroundStyle(ScheduleColor.textSubtle)
                    }
                    .font(.scheduleRowValue)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)

            if isPresetMissing {
                fieldMessage("Pick a preset to save it.")
            }

            Button {
                withAnimation(reduceMotion ? .none : .spring(response: 0.35, dampingFraction: 0.8)) {
                    isEditingDuration.toggle()
                }
            } label: {
                row {
                    rowLabel("Duration")
                } value: {
                    Text(ScheduleFormatter.shortDuration(durationBinding.wrappedValue))
                        .font(.scheduleRowValueEmphasized)
                        .foregroundStyle(ScheduleColor.textPrimary)
                        .contentTransition(.numericText())
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint(isEditingDuration ? "Hides the duration picker" : "Shows the duration picker")

            if isEditingDuration {
                DurationWheelPicker(duration: durationBinding)
                    .font(.scheduleRowValue)
                    .foregroundStyle(ScheduleColor.textDefault)
                    .frame(height: 212)
                    .id(Self.durationPickerID)
                    .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
            }
        }
        .scheduleCard()
    }

    // MARK: - Rows

    /// A 52 pt row with a fixed-width label on the left and a value on the
    /// right, or the value under the label at accessibility text sizes.
    private func row(
        @ViewBuilder label: () -> some View,
        @ViewBuilder value: () -> some View
    ) -> some View {
        let layout = isStackingRows
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 32))

        return layout {
            label()
                .frame(width: isStackingRows ? nil : 132, alignment: .leading)
            value()
                .frame(maxWidth: .infinity, alignment: isStackingRows ? .leading : .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, isStackingRows ? 12 : 0)
        .frame(minHeight: 52)
        .overlay(alignment: .top) { separator.padding(.horizontal, 16) }
    }

    /// A row's label, in the error color while its required value is missing.
    private func rowLabel(_ title: LocalizedStringKey, isMissing: Bool = false) -> some View {
        Text(title)
            .font(.scheduleRowLabel)
            .foregroundStyle(isMissing ? ScheduleColor.error : ScheduleColor.textDefault)
            .accessibilityValue(isMissing ? Text("Required") : Text(""))
    }

    /// The red line under a row whose required value is missing. It sits
    /// inside the card, so the keyboard doesn't cover it.
    private func fieldMessage(_ message: LocalizedStringKey) -> some View {
        Label(message, systemImage: "exclamationmark.circle.fill")
            .font(.scheduleFieldMessage)
            .foregroundStyle(ScheduleColor.error)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.bottom, 14)
            .transition(.opacity)
            .accessibilityHidden(true) // The label's "Required" value and the announcement cover it.
    }

    /// "Honeymoon" as an example name, or "Required" once a save attempt
    /// found the name empty.
    private var ritualNamePrompt: Text {
        isNameMissing
            ? Text("Required").foregroundStyle(ScheduleColor.error)
            : Text("Honeymoon").foregroundStyle(ScheduleColor.textDisabled)
    }

    private var presetValueColor: Color {
        if isPresetMissing { return ScheduleColor.error }
        return selectedPresetName == nil ? ScheduleColor.textDisabled : ScheduleColor.textSubtle
    }

    private var separator: some View {
        Rectangle()
            .fill(ScheduleColor.separator)
            .frame(height: 1)
    }

    // MARK: - Preset sheet

    private var presetSheet: some View {
        NavigationStack {
            List(presets) { preset in
                Button {
                    detail.presetId = preset.id
                    isShowingPresetSheet = false
                } label: {
                    HStack {
                        Text(preset.title)
                            .font(.scheduleRowValue)
                            .foregroundStyle(ScheduleColor.textDefault)
                        Spacer()
                        if detail.presetId == preset.id {
                            Image(systemName: "checkmark")
                                .foregroundStyle(ScheduleColor.accent)
                        }
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .listRowBackground(ScheduleColor.surfaceInset)
                .accessibilityAddTraits(detail.presetId == preset.id ? .isSelected : [])
            }
            .scrollContentBackground(.hidden)
            .background(ScheduleColor.backgroundTop)
            .navigationTitle("Select Preset")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isShowingPresetSheet = false
                    }
                }
            }
        }
        .environment(\.colorScheme, .dark)
        .presentationDetents([.medium, .large])
        .presentationBackground(ScheduleColor.backgroundTop)
    }
}
