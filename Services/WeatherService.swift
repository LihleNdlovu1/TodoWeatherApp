//
//  WeatherService.swift
//  Todo
//
//  Created by Lubelihle Ndlovu on 2025/06/22.
//

import Foundation
import Combine

class WeatherService: ObservableObject {
    @Published var weather: WeatherResponse?
    @Published var isLoading = false
    
    let apiKey = Config.weatherAPIKey
    let baseURL = Config.weatherBaseURL
    private var cancellables = Set<AnyCancellable>()
    
    // Fetching of the weather
    func fetchWeather(for city: String = "Johannesburg") async {
        await fetchWeather(city: city)
    }
    
    func fetchWeather(city: String = "Johannesburg") async {
        print("🌦️ Starting weather fetch for: \(city)")
        
        await MainActor.run {
            isLoading = true
        }
        
        let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        let urlString = "\(baseURL)?key=\(apiKey)&q=\(encodedCity)&days=1&aqi=no&alerts=no"
        
        guard let url = URL(string: urlString) else {
            await MainActor.run { isLoading = false }
            return
        }
        
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 30
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                
                let decoded = try decoder.decode(WeatherResponse.self, from: data)
                print("✅ Successfully decoded weather data")
                print("🌡️ Temperature: \(decoded.current.tempC)°C")
                print("📍 Location: \(decoded.location.name), \(decoded.location.country)")
                
                await MainActor.run {
                    self.weather = decoded
                    self.isLoading = false
                }
            } else {
                await MainActor.run { isLoading = false }
            }
        } catch {
            print("❌ Error: \(error)")
            await MainActor.run { isLoading = false }
        }
    }
    
    func fetchWeatherWithLocation(_ locationManager: LocationManager) async {
        let locationString = locationManager.getCurrentLocationString()
        print("🎯 Fetching weather for coordinates: \(locationString)")
        await fetchWeather(city: locationString)
    }
    
    // MARK: - Convenience Properties
    var currentTemperature: String {
        guard let weather = weather else { return "--" }
        return "\(Int(weather.current.tempC))°"
    }
    
    var sunrise: String {
        guard let astro = weather?.forecast.forecastday.first?.astro else { return "--:--" }
        return astro.sunrise
    }
    
    var sunset: String {
        guard let astro = weather?.forecast.forecastday.first?.astro else { return "--:--" }
        return astro.sunset
    }
    
    var locationName: String {
        guard let weather = weather else { return "Loading..." }
        return "\(weather.location.name), \(weather.location.country)"
    }
    
    var conditionText: String {
        weather?.current.condition.text ?? "Loading..."
    }
    
    var conditionIcon: String {
        weather?.current.condition.icon ?? ""
    }
    
    func refreshWeather(with locationManager: LocationManager) {
        Task {
            await fetchWeatherWithLocation(locationManager)
        }
    }
    }

