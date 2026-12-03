//
//  PersonalizationQuestionTitleSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 18/11/26.
//

import SwiftUI

/// The bold serif question with one italic, colored phrase, e.g. "When does your *me-time* begin?".
///
/// Pages pass the whole sentence as one `Text` (with the phrase interpolated), so the
/// wording stays in the page that owns it.
struct PersonalizationQuestionTitleSubComponent: View {
    let text: Text

    var body: some View {
        text
            .font(.lora(size: 34, weight: .bold, relativeTo: .largeTitle))
            .foregroundStyle(.white)
            .lineSpacing(6)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

extension Text {
    /// The emphasised phrase inside a question title.
    func personalizationHighlight(_ color: Color) -> Text {
        font(.lora(size: 34, weight: .bold, italic: true, relativeTo: .largeTitle))
            .foregroundStyle(color)
    }
}

#Preview {
    PersonalizationQuestionTitleSubComponent(
        text: Text("Which place brings you \(Text("calm").personalizationHighlight(PersonalizationColor.sand))?")
    )
    .padding()
    .background(PersonalizationColor.backgroundTop)
}
