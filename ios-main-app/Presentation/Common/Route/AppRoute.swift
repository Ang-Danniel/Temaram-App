//
//  AppRoute.swift
//  ios-main-app
//
//  Created by Danniel on 14/11/26.
//

import SwiftUI

/// A thread-safe global singleton router managing the central `NavigationStack` path state.
///
/// Utilizing iOS 17's `@Observable` macro and `@MainActor` isolation, `AppRoute` automatically triggers
/// UI updates across observing views when the navigation stack mutates on the main thread.
@Observable
@MainActor
final class AppRoute {
    
    // MARK: - Properties
    
    /// The active navigation path hierarchy bound directly to `NavigationStack(path:)`.
    var path: [Route] = []
    
    /// Shared singleton instance.
    static let shared = AppRoute()
    
    private init() {}
    
    // MARK: - Navigation Controls
    
    /// Pushes a new route destination onto the navigation stack.
    /// - Parameter route: The target `Route` destination to append.
    static func push(_ route: Route) {
        shared.path.append(route)
    }
    
    /// Replaces the current top-most route on the navigation stack with a new destination.
    /// - Parameter route: The target `Route` to replace the active screen with.
    static func replace(_ route: Route) {
        if !shared.path.isEmpty {
            shared.path.removeLast()
        }
        shared.path.append(route)
    }
    
    /// Pops the top-most view off the navigation stack.
    static func pop() {
        if !shared.path.isEmpty {
            shared.path.removeLast()
        }
    }
    
    /// Clears the entire navigation stack, popping back to the root view.
    static func popToRoot() {
        shared.path.removeAll()
    }
}
