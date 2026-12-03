//
//  TemaramControlScentIntensity.swift
//  ios-main-app
//
//  Created by Danniel on 19/11/26.
//

/// How strongly the device diffuses its scent.
enum TemaramControlScentIntensity: CaseIterable, Identifiable {
    case low
    case mid
    case high

    var id: Self { self }

    var title: String {
        switch self {
        case .low: "Low"
        case .mid: "Mid"
        case .high: "High"
        }
    }
}
