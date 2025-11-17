//
//  WeatherService.swift
//  Todo
//
//  Created by Lubelihle Ndlovu on 2025/06/22.
//  Refactored to follow SOLID principles (SRP, DIP) and use DI
//

import Foundation
import Combine

// MARK: - Protocol Definitions

/// Protocol for network operations - follows SRP
protocol NetworkServiceProtocol {
    func fetch<T: Decodable>(from url: URL) async throws -> T
}

/// Concrete implementation of network service
final class NetworkService: NetworkServiceProtocol {
    func fetch<T: Decodable>(from url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NetworkError.invalidResponse
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(T.self, from: data)
    }
}

enum NetworkError: Error {
    case invalidResponse
    case decodingError
}

/// Protocol defining weather service contract
protocol WeatherServiceProtocol {
    var weather: WeatherResponse? { get }
    var isLoading: Bool { get }
    var weatherPublisher: Published<WeatherResponse?>.Publisher { get }
    var loadingPublisher: Published<Bool>.Publisher { get }
    
    func fetchWeather(for city: String) async
    func fetchWeather(latitude: Double, longitude: Double) async
}

/// Concrete implementation of WeatherServiceProtocol
/// Single Responsibility: Fetching and managing weather data
final class WeatherService: ObservableObject, WeatherServiceProtocol {
    @Published private(set) var weather: WeatherResponse?
    @Published private(set) var isLoading = false
    
    var weatherPublisher: Published<WeatherResponse?>.Publisher { $weather }
    var loadingPublisher: Published<Bool>.Publisher { $isLoading }
    
    private let networkService: NetworkServiceProtocol
    private let apiKey: String
    private let baseURL: String
    
    // Dependency Injection via initializer
    init(networkService: NetworkServiceProtocol = NetworkService(),
         apiKey: String = Config.weatherAPIKey,
         baseURL: String = Config.weatherBaseURL) {
        self.networkService = networkService
        self.apiKey = apiKey
        self.baseURL = baseURL
    }
    
    // MARK: - WeatherServiceProtocol Implementation
    
    /// Fetch weather by city name
    func fetchWeather(for city: String = "Johannesburg") async {
        print("🌦️ Starting weather fetch for: \(city)")
        
        await MainActor.run { isLoading = true }
        
        let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        let urlString = "\(baseURL)?key=\(apiKey)&q=\(encodedCity)&days=1&aqi=no&alerts=no"
        
        guard let url = URL(string: urlString) else {
            await MainActor.run { isLoading = false }
            return
        }
        
        await fetchWeatherData(from: url)
    }
    
    /// Fetch weather by coordinates
    func fetchWeather(latitude: Double, longitude: Double) async {
        print("🌦️ Starting weather fetch for coordinates: \(latitude), \(longitude)")
        
        await MainActor.run { isLoading = true }
        
        let urlString = "\(baseURL)?key=\(apiKey)&q=\(latitude),\(longitude)&days=1&aqi=no&alerts=no"
        
        guard let url = URL(string: urlString) else {
            await MainActor.run { isLoading = false }
            return
        }
        
        await fetchWeatherData(from: url)
    }
    
    // MARK: - Private Helper Methods (SRP)
    
    /// Single responsibility: fetch and decode weather data
    private func fetchWeatherData(from url: URL) async {
        do {
            let decoded: WeatherResponse = try await networkService.fetch(from: url)
            print("✅ Successfully decoded weather data")
            print("🌡️ Temperature: \(decoded.current.tempC)°C")
            print("📍 Location: \(decoded.location.name), \(decoded.location.country)")
            
            await MainActor.run {
                self.weather = decoded
                self.isLoading = false
            }
        } catch {
            print("❌ Error: \(error)")
            await MainActor.run { isLoading = false }
        }
    }
    
}

