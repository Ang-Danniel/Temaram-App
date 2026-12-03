
import Foundation

class UserOnBoardingStateRepositoryImpl: UserOnBoardingStateRepository {
    
    /// Remote data source responsible for executing HTTP network calls for schedule endpoints.
    private let dataSource: UserOnBoardingStateDataSourceProtocol
    
    /// Initializes `ScheduleRepositoryImpl` with its required data source dependency.
    ///
    /// - Parameter dataSource: The remote data source handling schedule network API calls.
    init(dataSource: UserOnBoardingStateDataSourceProtocol) {
        self.dataSource = dataSource
    }
    
    func getUserOnBoardingPersonalizationState() async -> ProcessResultData<UserOnBoardingPersonalizationState> {
        do {
            let response = try await dataSource.getUserOnBoardingPersonalizationState()

            return ProcessResultData(
                message: "State captured successfully.",
                success: true,
                data: response.toEntity()
            )
        } catch let httpError as HttpError {
            switch httpError {
            case .unauthorized:
                return .errorObject(message: "Session expired. Please log in again.", exception: httpError)
            case .badResponse(let statusCode):
                return .errorObject(message: "Failed to create schedule (Error \(statusCode)).", exception: httpError)
            case .decodingError:
                return .errorObject(message: "Failed to parse the server response.", exception: httpError)
            case .invalidUrl:
                return .errorObject(message: "Invalid API endpoint address.", exception: httpError)
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred while creating the schedule.",
                exception: error
            )
        }
    }
    
    func finishUserOnBoardingPersonalizationState() async -> ProcessResultData<Void> {
        do {
            try await dataSource.finishUserOnBoardingPersonalizationState()

            return ProcessResultData(
                message: "State captured successfully.",
                success: true,
                data: nil
            )
        } catch let httpError as HttpError {
            switch httpError {
            case .unauthorized:
                return .errorObject(message: "Session expired. Please log in again.", exception: httpError)
            case .badResponse(let statusCode):
                return .errorObject(message: "Failed to create schedule (Error \(statusCode)).", exception: httpError)
            case .decodingError:
                return .errorObject(message: "Failed to parse the server response.", exception: httpError)
            case .invalidUrl:
                return .errorObject(message: "Invalid API endpoint address.", exception: httpError)
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred while creating the schedule.",
                exception: error
            )
        }
    }
    
    func getUserOnBoardingPairingDeviceState() async -> ProcessResultData<UserOnBoardingPairingDeviceState> {
        do {
            let response = try await dataSource.getUserOnBoardingPairingDeviceState()

            return ProcessResultData(
                message: "State captured successfully.",
                success: true,
                data: response.toEntity()
            )
        } catch let httpError as HttpError {
            switch httpError {
            case .unauthorized:
                return .errorObject(message: "Session expired. Please log in again.", exception: httpError)
            case .badResponse(let statusCode):
                return .errorObject(message: "Failed to create schedule (Error \(statusCode)).", exception: httpError)
            case .decodingError:
                return .errorObject(message: "Failed to parse the server response.", exception: httpError)
            case .invalidUrl:
                return .errorObject(message: "Invalid API endpoint address.", exception: httpError)
            }
        } catch let urlError as URLError {
            return .errorObject(
                message: "Failed to connect to the network. Please check your internet connection.",
                exception: urlError
            )
        } catch {
            return .errorObject(
                message: "An unexpected error occurred while creating the schedule.",
                exception: error
            )
        }
    }
}
