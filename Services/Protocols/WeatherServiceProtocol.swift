//
//  WeatherServiceProtocol.swift
//  TodoWeatherApp
//
//  Protocol abstraction for weather service (Dependency Inversion Principle)
//

import Foundation
import Combine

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
