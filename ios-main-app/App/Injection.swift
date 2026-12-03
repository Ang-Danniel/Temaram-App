//
//  Injection.swift
//  ios-main-app
//
//  Created by Nazwa Sapta Pradana on 01/11/26.
//

import Foundation
import Swinject

/// The central Dependency Injection (DI) container instance managed by Swinject.
///
/// Serves as the single registry for resolving shared dependencies and services across the application.
let container = Container()

/// Applies every module injector to the shared `container`.
///
/// **When to call & Use Case:**
/// Call this function once during the application launch lifecycle (e.g., in `@main App.init()`)
/// before any views or UI flows are rendered. Each module registers its own graph in its own
/// injector (`AuthInjector`, `OnBoardingInjector`, `PresetInjector`); add new modules to the list below.
///
/// **Usage Example:**
/// ```swift
/// @main
/// struct MyApp: App {
///     init() {
///         // Setup DI container before UI loads
///         initInjection()
///     }
///
///     var body: some Scene {
///         WindowGroup {
///             MainApp(viewModel: mainAppViewModel)
///         }
///     }
/// }
/// ```
func initInjection() {
    Assembler(container: container)
        .apply(
            assemblies: [
                AuthInjector(),
                PresetInjector(),
                ScheduleInjector(),
                DeviceInjector(),
                RoomInjector(),
                AVInjector(),
                UserOnBoardingStateInjector()
            ],
        )
}
