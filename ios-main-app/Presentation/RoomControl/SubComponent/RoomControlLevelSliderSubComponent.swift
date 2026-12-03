//
//  RoomControlLevelSliderSubComponent.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

import SwiftUI

/// A wide slider for brightness or volume: drag anywhere on it to set the level.
struct RoomControlLevelSliderSubComponent: View {

    let title: String
    @Binding var value: Double
    let fillColor: Color

    @State private var width: CGFloat = 0

    var body: some View {
        ZStack(alignment: .leading) {
            RoomControlColor.sliderTrack

            fillColor
                .scaleEffect(x: value, anchor: .leading)

            HStack {
                Text(title)
                    .foregroundStyle(RoomControlColor.sliderLabel)
                Spacer()
                Text(value, format: .percent.precision(.fractionLength(0)))
                    .foregroundStyle(.white)
                    .monospacedDigit()
            }
            .font(.roomControlCardDetail)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            // The slider keeps its fixed 46 pt height.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .shadow(color: .black.opacity(0.25), radius: 5, y: 4)
            .padding(.horizontal, 12)
        }
        .frame(height: 46)
        .clipShape(.rect(cornerRadius: 16))
        .contentShape(.rect)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    guard width > 0 else { return }
                    value = min(max(drag.location.x / width, 0), 1)
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(Text(value, format: .percent.precision(.fractionLength(0))))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: value = min(value + 0.1, 1)
            case .decrement: value = max(value - 0.1, 0)
            @unknown default: break
            }
        }
    }
}

#Preview {
    @Previewable @State var value = 0.75
    RoomControlLevelSliderSubComponent(title: "Brightness", value: $value, fillColor: RoomControlColor.warmLight)
        .padding()
        .background(RoomControlColor.surfaceInset)
}
