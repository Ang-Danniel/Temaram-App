//
//  Date+ToHHmm.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 06/11/26.
//

import Foundation

extension Date {
    /// Mengubah Date menjadi String berformat "HH:mm"
    var toHHmm: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "HH:mm"
        return f.string(from: self)
    }
}
