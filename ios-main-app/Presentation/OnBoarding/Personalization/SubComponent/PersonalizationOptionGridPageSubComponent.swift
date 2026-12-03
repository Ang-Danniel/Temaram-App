//
//  PersonalizationOptionGridPageSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// Both questions: a title over a two-column grid of photo cards.
/// The grid scrolls under the floating "Next" button.
struct PersonalizationOptionGridPageSubComponent: View {
    let title: Text
    let options: [PersonalizationOption]
    let isSelected: (PersonalizationOption) -> Bool
    let onToggle: (PersonalizationOption) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        // 14 + the 10pt top margin below keeps the design's 24pt gap under the title.
        VStack(spacing: 14) {
            PersonalizationQuestionTitleSubComponent(text: title)
                .padding(.horizontal, 16)

            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(options) { option in
                        PersonalizationOptionCardSubComponent(
                            option: option,
                            isSelected: isSelected(option),
                            onToggle: { onToggle(option) }
                        )
                    }
                }
                .padding(.horizontal, 32)
            }
            .scrollIndicators(.hidden)
            // Room for the selected cards' glow, which the scroll view would clip.
            .contentMargins(.top, 10, for: .scrollContent)
            // Room to scroll the last row clear of the "Next" button.
            .contentMargins(.bottom, 96, for: .scrollContent)
        }
    }
}

#Preview {
    @Previewable @State var viewModel = PersonalizationViewModel(step: .place)

    PersonalizationOptionGridPageSubComponent(
        title: Text("Which place brings you \(Text("calm").personalizationHighlight(PersonalizationColor.sand))?"),
        options: viewModel.places,
        isSelected: viewModel.isPlaceSelected,
        onToggle: viewModel.togglePlace
    )
    .background(PersonalizationColor.backgroundTop)
}
