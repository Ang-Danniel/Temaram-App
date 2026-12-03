# Architecture

The app follows **Clean Architecture** with **MVVM** in the presentation
layer. UI is **SwiftUI only**. The app only talks to a cloud REST API.

## Layers and the dependency rule

| Layer | Responsibility | May depend on |
| --- | --- | --- |
| **App** | Entry point and dependency injection (Swinject). | Every layer |
| **Presentation** | Screens, view models, navigation, and UI helpers. | Domain |
| **Domain** | Entities, use cases, and repository protocols. | Nothing |
| **Data** | Data sources, DTOs, and repository implementations. | Domain |

- **Domain imports nothing** from other layers.
- Presentation reaches data only through Domain use cases.
- Data implements the repository protocols declared in Domain.

> The network helper currently lives in `Data/DataSource/NetworkHelper/`.
> It can be extracted into its own package later for modularity.

## Folder guide

### `ios-main-app/App/`

App entry point and startup.

| Folder / file | Purpose |
| --- | --- |
| `MyApp.swift` | `@main` entry point, app lifecycle and scene setup. |
| `Injection.swift` | Holds the shared Swinject `container` and `initInjection()`. |
| `DI/` | One `<Module>Injector` (`Assembly`) per module: `AuthInjector`, `AVInjector`, `DeviceInjector`, `PresetInjector`, `RoomInjector`, `ScheduleInjector`, `UserOnBoardingStateInjector`. Each registers its data sources, repositories, and use cases. |

View models are **not** registered in the container. Views build their view
model from the use cases they resolve. (This is because ViewModel is supposed to be cheap to recreate and there is no reason to always keep them in memory.

### `ios-main-app/Presentation/`

Everything the user sees: SwiftUI screens and their view models.

| Folder | Purpose |
| --- | --- |
| `<Feature>/` | One folder per feature (`Account`, `AmbiencePlayer`, `AmbienceTransition`, `Device`, `HumieChat`, `Main`, `OnBoarding`, `PresetLibrary`, `RoomControl`, `Schedule`, `SignIn`). Holds the feature's `<Name>View` and `<Name>ViewModel`. |
| `<Feature>/SubComponent/` | Smaller views used only by that feature. Larger features nest sub-features the same way (e.g. `OnBoarding/PairingDevice/`, `Schedule/Create/`). |
| `Common/Route/` | Navigation: `AppRoute` (the shared router that owns the `NavigationStack` path) and the `Route` enum. |
| `Common/State/` | Shared UI state enums: `ScreenState` and `ProcessState`. |
| `Common/Styles/` | Typography and font helpers. |
| `Common/Image/` | Remote image loading and caching, animated SVG. |
| `Common/Haptics/` | `HapticManager` and haptic bindings. |
| `Common/View/` | Reusable views (e.g. `ShimmerView`). |
| `Common/Preview/` | Preview data shared across features. |

Rules to Follow:

- Use `@Observable` for view models. The minimum iOS version supports it,
  so there is no reason not to.
- One view has exactly one view model. The view model manages all the
  Domain use cases the view needs.
- If a view model can't be previewed as is, put it behind a protocol so a
  mock can drive the SwiftUI preview.
- Navigate with `AppRoute` and `Route` cases. If a tab bar exists, prefer
  using it.
- If the same group of usecase is used in couple of ViewModels, considered making it a Facade Pattern

### `ios-main-app/Domain/`

Business rules. Pure Swift, easy to unit test.

| Folder | Purpose |
| --- | --- |
| `Entities/` | Core business models, grouped by feature (e.g. `Room`, `Schedule`, `Preset`). Plain structs, no JSON or SDK concerns. |
| `UseCases/` | One business action each (e.g. `ListRoomsUseCase`, `CreateRoomUseCase`), grouped by feature. Each consumes repository protocols. |
| `Repositories/` | Repository **protocols** only. They describe what the domain needs, not how it is fetched. |
| `Common/` | Shared domain types, such as the `ProcessResultData<T>` result wrapper. |

### `ios-main-app/Data/`

Where data comes from and how it becomes domain entities.

| Folder | Purpose |
| --- | --- |
| `DataSource/APIDataSource/` | REST data sources, one per feature (e.g. `RoomDataSource`). |
| `DataSource/LocalDataSource/` | Local storage data sources (e.g. favorite and recent presets). |
| `DataSource/Audio/` | Microphone capture and speech transcription. |
| `DataSource/NetworkHelper/` | `HttpRequest`, `HttpMethod`, `HttpError`, token handling, and `KeychainHelper`. |
| `DTOs/` | `Codable` request and response models, shaped like the wire format and grouped by feature. Each DTO maps itself to a domain entity with `toEntity()`. |
| `DTOs/Extension/` | Date and string conversion helpers used by DTOs. |
| `Model/` | Shared response envelope (`BaseResponse`). |
| `Repositories/` | `<Name>RepositoryImpl` classes that implement the Domain repository protocols using the data sources. |
### `ios-main-app/Resources/`

| Folder / file | Purpose |
| --- | --- |
| `AppIcon.xcassets`, `Colors.xcassets` | App icon and color assets. |
| `Common/` | Shared icons. |
| `Fonts/` | Bundled fonts (Lora, Satoshi) and their licenses. |
| `<Feature>/` | Assets used only by that feature. |
