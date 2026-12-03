//
//  AudioTrack.swift
//  ios-main-app
//
//  Created by Danniel on 27/10/26.
//

import Foundation

/// A song or noise track the device can play.
struct AudioTrack: Identifiable, Hashable {
    let id: String
    var title: String
    var duration: Duration?
}
