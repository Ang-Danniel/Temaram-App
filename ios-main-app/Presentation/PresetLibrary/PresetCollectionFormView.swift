//
//  PresetCollectionFormView.swift
//  ios-main-app
//
//  Created by Danniel on 22/11/26.
//

import SwiftUI

/// The sheet that makes a new collection or changes one: its name and the
/// color of its folder, with the folder drawn above as it will look.
struct PresetCollectionFormView: View {
    enum Mode {
        case create
        case edit(PresetCollection)
    }

    let mode: Mode
    /// Saves the name and color.
    /// - Returns: The message to show when it couldn't be saved.
    var onSave: (String, PresetCollectionColor) async -> String?

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var color: PresetCollectionColor
    @State private var isSaving = false
    @State private var errorMessage: String?
    @FocusState private var isNameFocused: Bool

    /// Long enough for most names, short enough to read on a folder tab.
    private static let maxNameLength = 30

    init(mode: Mode, onSave: @escaping (String, PresetCollectionColor) async -> String?) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .create:
            _name = State(initialValue: "")
            _color = State(initialValue: .sage)
        case .edit(let collection):
            _name = State(initialValue: collection.name)
            _color = State(initialValue: collection.color)
        }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var title: LocalizedStringKey {
        switch mode {
        case .create: "New Collection"
        case .edit: "Edit Collection"
        }
    }

    private var confirmTitle: LocalizedStringKey {
        switch mode {
        case .create: "Create"
        case .edit: "Save"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    folderPreview

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Name")
                            .font(.presetLibraryHeadline)
                            .foregroundStyle(PresetLibraryColor.textDefault)

                        TextField("e.g. Night Routine", text: $name)
                            .font(.presetLibraryBody)
                            .foregroundStyle(PresetLibraryColor.textDefault)
                            .focused($isNameFocused)
                            .submitLabel(.done)
                            .onSubmit(save)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(PresetLibraryColor.surfaceInset, in: .rect(cornerRadius: 12))
                            .onChange(of: name) { _, newValue in
                                if newValue.count > Self.maxNameLength {
                                    name = String(newValue.prefix(Self.maxNameLength))
                                }
                            }

                        if let errorMessage {
                            Text(errorMessage)
                                .font(.presetLibraryFootnote)
                                .foregroundStyle(PresetLibraryColor.borderSecondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Color")
                            .font(.presetLibraryHeadline)
                            .foregroundStyle(PresetLibraryColor.textDefault)

                        PresetCollectionColorPickerSubComponent(selection: $color)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background {
                LinearGradient(
                    colors: [PresetLibraryColor.backgroundTop, PresetLibraryColor.backgroundBottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Button(confirmTitle, action: save)
                            .disabled(trimmedName.isEmpty)
                    }
                }
            }
        }
        .environment(\.colorScheme, .dark)
        .presentationDetents([.medium, .large])
        .presentationBackground(PresetLibraryColor.backgroundTop)
        .interactiveDismissDisabled(isSaving)
        .onAppear {
            if case .create = mode { isNameFocused = true }
        }
    }

    /// The folder as it will sit in the stack.
    private var folderPreview: some View {
        let placeholder = String(localized: "New Collection")
        let preview = PresetCollection(
            name: trimmedName.isEmpty ? placeholder : trimmedName,
            color: color,
            origin: .user
        )
        return PresetLibraryFolderSubComponent(
            folder: .collection(preview),
            tab: PresetLibraryFolderStack.newCollectionTab,
            height: 120
        )
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .padding(.top, 12)
        .animation(.snappy, value: color)
    }

    private func save() {
        guard !trimmedName.isEmpty, !isSaving else { return }
        Task {
            isSaving = true
            errorMessage = await onSave(trimmedName, color)
            isSaving = false
            if errorMessage == nil { dismiss() }
        }
    }
}

#if DEBUG
#Preview("Create") {
    Color.black
        .sheet(isPresented: .constant(true)) {
            PresetCollectionFormView(mode: .create) { _, _ in nil }
        }
}

#Preview("Edit") {
    Color.black
        .sheet(isPresented: .constant(true)) {
            PresetCollectionFormView(mode: .edit(PresetPreviewData.collections[0])) { _, _ in nil }
        }
}

#Preview("Save fails") {
    Color.black
        .sheet(isPresented: .constant(true)) {
            PresetCollectionFormView(mode: .create) { _, _ in "Couldn't save the collection. Try again." }
        }
}
#endif
