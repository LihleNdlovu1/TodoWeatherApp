import Foundation
import Combine

/// WeatherViewModel - MVVM Pattern
/// Single Responsibility: Presentation logic for weather data
/// Uses Dependency Injection for testability and loose coupling
final class WeatherViewModel: ObservableObject {
    // MARK: - Published Properties (View State)
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var conditionText: String = "Loading..."
    @Published private(set) var currentTemperature: String = "--"
    @Published private(set) var locationName: String = "Loading..."
    @Published private(set) var sunrise: String = "--:--"
    @Published private(set) var sunset: String = "--:--"
    @Published private(set) var conditionIcon: String = ""
    
    // MARK: - Dependencies (Injected via DIP)
    private let weatherService: WeatherServiceProtocol
    private let locationService: LocationServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Dependency Injection
    init(weatherService: WeatherServiceProtocol,
         locationService: LocationServiceProtocol) {
        self.weatherService = weatherService
        self.locationService = locationService
        bind()
    }
    
    // MARK: - Private Methods
    
    /// Bind service data to view state (MVVM pattern)
    private func bind() {
        // Bind loading state
        weatherService.loadingPublisher
            .receive(on: DispatchQueue.main)
            .assign(to: &$isLoading)
        
        // Bind weather data and transform for presentation
        weatherService.weatherPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] weather in
                self?.updateViewState(with: weather)
            }
            .store(in: &cancellables)
    }
    
    /// Transform domain model to view state (Presentation Logic - SRP)
    private func updateViewState(with weather: WeatherResponse?) {
        guard let weather = weather else {
            conditionText = "Loading..."
            currentTemperature = "--"
            locationName = "Loading..."
            sunrise = "--:--"
            sunset = "--:--"
            conditionIcon = ""
            return
        }
        
        // Transform data for presentation
        conditionText = weather.current.condition.text
        currentTemperature = "\(Int(weather.current.tempC))°"
        locationName = "\(weather.location.name), \(weather.location.country)"
        conditionIcon = weather.current.condition.icon
        
        if let astro = weather.forecast.forecastday.first?.astro {
            sunrise = astro.sunrise
            sunset = astro.sunset
        }
    }
    
    // MARK: - Public Methods (View Actions)
    
    /// Load initial weather data
    func load() {
        locationService.requestLocation()
        Task { await weatherService.fetchWeather(for: "Johannesburg") }
    }
    
    /// Refresh weather data based on location availability
    @MainActor
    func refresh() async {
        if locationService.isLocationEnabled,
           let location = locationService.location {
            await weatherService.fetchWeather(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
            )
        } else {
            await weatherService.fetchWeather(for: "Johannesburg")
        }
    }
}
