//
//  ImageCache.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 05/11/26.
//

import UIKit
import Observation

@Observable
@MainActor
final class ImageCache {
    static let shared = ImageCache()

    @ObservationIgnored
    private var storage: [String: RemoteImageContent] = [:]

    @ObservationIgnored
    private var order: [String] = []

    @ObservationIgnored
    private let maxItems = 20

    private init() {}

    func get(_ key: String) -> RemoteImageContent? {
        guard let content = storage[key] else { return nil }

        // Update LRU order
        if let index = order.firstIndex(of: key) {
            order.remove(at: index)
            order.append(key)
        }

        return content
    }

    func set(_ content: RemoteImageContent, for key: String) {
        // Update existing
        if storage[key] != nil {
            storage[key] = content
            _ = get(key)
            return
        }

        // Evict oldest if full
        if storage.count >= maxItems, let oldest = order.first {
            storage.removeValue(forKey: oldest)
            order.removeFirst()
        }

        storage[key] = content
        order.append(key)
    }

    func clear() {
        storage.removeAll()
        order.removeAll()
    }
}

