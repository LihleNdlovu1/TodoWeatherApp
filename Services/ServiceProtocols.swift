//
//  ServiceProtocols.swift
//  TodoWeatherApp
//
//  Service Protocol Abstractions - Dependency Inversion Principle
//  All service protocols in one file for easier Xcode project management
//

import Foundation
import Combine
import CoreLocation

// MARK: - Network Service Protocol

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

// MARK: - Weather Service Protocol

/// Protocol defining weather service contract
/// Follows Interface Segregation Principle - only essential methods
protocol WeatherServiceProtocol {
    var weather: WeatherResponse? { get }
    var isLoading: Bool { get }
    var weatherPublisher: Published<WeatherResponse?>.Publisher { get }
    var loadingPublisher: Published<Bool>.Publisher { get }
    
    func fetchWeather(for city: String) async
    func fetchWeather(latitude: Double, longitude: Double) async
}

// MARK: - Location Service Protocol

/// Protocol defining location service contract
protocol LocationServiceProtocol {
    var location: CLLocation? { get }
    var isLocationEnabled: Bool { get }
    var locationError: String? { get }
    var locationPublisher: Published<CLLocation?>.Publisher { get }
    var isLocationEnabledPublisher: Published<Bool>.Publisher { get }
    
    func requestLocation()
}
