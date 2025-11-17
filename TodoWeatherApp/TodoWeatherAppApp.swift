//
//  TodoWeatherAppApp.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//

import SwiftUI
import SwiftData

// MARK: - Dependency Injection Container

/// Dependency Container - Manages app-wide dependencies
/// Implements Service Locator pattern for DI
final class DependencyContainer {
    static let shared = DependencyContainer()
    
    // MARK: - Services (Singletons)
    private(set) lazy var weatherService: WeatherServiceProtocol = {
        WeatherService(
            networkService: NetworkService(),
            apiKey: Config.weatherAPIKey,
            baseURL: Config.weatherBaseURL
        )
    }()
    
    private(set) lazy var locationService: LocationServiceProtocol = {
        LocationManager()
    }()
    
    // Note: New services (NotificationService, AnalyticsService, OutfitSuggestionService)
    // are created inline in views since they're not in Xcode project yet
    
    // MARK: - ViewModels Factory Methods
    // Note: ViewModels in Features folder need to be added to Xcode project
    // For now, they will create their own instances using DependencyContainer.shared
    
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

@main
struct TodoWeatherAppApp: App {
    // Dependency Injection Container
    private let dependencies = DependencyContainer.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: TaskModel.self)
                .environment(\.dependencies, dependencies)
        }
    }
}
