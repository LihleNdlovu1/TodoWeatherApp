//
//  DependencyContainer.swift
//  TodoWeatherApp
//
//  Dependency Injection Container
//  Follows Dependency Inversion Principle and provides centralized dependency management
//

import Foundation
import SwiftUI

/// Dependency Container - Manages app-wide dependencies
/// Implements Service Locator pattern for DI
final class DependencyContainer {
    static let shared = DependencyContainer()
    
    // MARK: - Services (Singletons)
    private(set) lazy var networkService: NetworkServiceProtocol = {
        NetworkService()
    }()
    
    private(set) lazy var weatherService: WeatherServiceProtocol = {
        WeatherService(
            networkService: networkService,
            apiKey: Config.weatherAPIKey,
            baseURL: Config.weatherBaseURL
        )
    }()
    
    private(set) lazy var locationService: LocationServiceProtocol = {
        LocationManager()
    }()
    
    // MARK: - ViewModels Factory Methods
    
    func makeWeatherViewModel() -> WeatherViewModel {
        WeatherViewModel(
            weatherService: weatherService,
            locationService: locationService
        )
    }
    
    func makeTaskListViewModel() -> TaskListViewModel {
        TaskListViewModel()
    }
    
    func makeAddTaskViewModel() -> AddTaskViewModel {
        AddTaskViewModel()
    }
    
    private init() {}
}

// MARK: - Environment Key for SwiftUI DI

struct DependencyContainerKey: EnvironmentKey {
    static let defaultValue: DependencyContainer = .shared
}

extension EnvironmentValues {
    var dependencies: DependencyContainer {
        get { self[DependencyContainerKey.self] }
        set { self[DependencyContainerKey.self] = newValue }
    }
}
