import SwiftUI
import Swinject

/// The primary entry point of the application lifecycle.
///
/// `MyApp` conforms to SwiftUI's `App` protocol and serves as the root executable driver for the application.
/// It is responsible for bootstrapping the dependency injection (DI) container and declaring the main window scene hierarchy.
///
/// **When to use & Use Case:**
/// Marked with the `@main` attribute to designate the single executable entry point of the app process.
/// Use its `init()` initializer to execute critical startup configurations—such as setting up Swinject containers—before any views are rendered.
///
/// **Usage Example:**
/// ```swift
/// @main
/// struct MyApp: App {
///     private let mainAppViewModel: MainAppViewModel
///
///     init() {
///         initInjection()
///         mainAppViewModel = Self.makeMainAppViewModel()
///     }
///
///     var body: some Scene {
///         WindowGroup {
///             MainApp(
///                 viewModel: mainAppViewModel,
///                 roomsUseCase: container.resolve(GetOrCreateRoomsUseCase.self)
///             )
///         }
///     }
/// }
/// ```
@main
struct MyApp: App {

    /// Root of the phase flow. Built once here, the composition root, so `MainApp`
    /// only takes its dependencies through `init(viewModel:)`.
    private let mainAppViewModel: MainAppViewModel

    /// Initializes the application's root state and dependency injection graph.
    ///
    /// **When it happens & Use Case:**
    /// Executed exactly once by the system process during the app launch lifecycle. Calling `initInjection()`
    /// inside this initializer guarantees that all singletons, data sources, repositories, use cases, and controllers
    /// are registered in Swinject before `MainApp` or any child views attempt to resolve them.
    ///
    /// - Note: Synchronous setup tasks inside `init()` should remain lightweight to preserve fast app startup times.
    init() {
        initInjection()
        mainAppViewModel = Self.makeMainAppViewModel()
    }
    
    /// The root scene hierarchy declaring the application's main user interface window.
    ///
    /// **Use Case:**
    /// Defines the primary `WindowGroup` scene hosting `MainApp`. On iOS, `WindowGroup` manages windowing,
    /// scene restoration, and root navigation transitions across device rotations and multi-window environments.
    var body: some Scene {
        WindowGroup {
            MainApp(
                viewModel: mainAppViewModel,
                roomsUseCase: container.resolve(GetOrCreateRoomsUseCase.self)
            )
        }
    }

    /// Builds `MainAppViewModel` from use cases resolved in the Swinject container.
    private static func makeMainAppViewModel() -> MainAppViewModel {
        guard
            let authFacade = container.resolve(AuthFacade.self),
            let getPersonalizationState = container.resolve(GetUserOnBoardingPersonalizationStateUseCaseProtocol.self),
            let finishPersonalizationState = container.resolve(FinishUserOnBoardingPersonalizationStateUseCaseProtocol.self),
            let getPairingDeviceState = container.resolve(GetUserOnBoardingPairingDeviceStateUseCaseProtocol.self)
        else {
            fatalError("Failed to resolve MainAppViewModel's dependencies from the Swinject DI container.")
        }
        return MainAppViewModel(
            authFacade: authFacade,
            getPersonalizationStateUseCase: getPersonalizationState,
            finishPersonalizationStateUseCase: finishPersonalizationState,
            getPairingDeviceStateUseCase: getPairingDeviceState
        )
    }
}
