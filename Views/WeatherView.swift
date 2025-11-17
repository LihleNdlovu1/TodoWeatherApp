//
//  WeatherView.swift
//  Todo
//
//  Created by Lubelihle Ndlovu on 2025/06/22.
//


import SwiftUI
import Charts
import Combine

// MARK: - WeatherViewModel (MVVM Pattern with DI)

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
    @Published private(set) var weather: WeatherResponse? = nil
    @Published private(set) var temperatureC: Double = 0
    @Published private(set) var windSpeed: Double = 0
    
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
            self.weather = nil
            temperatureC = 0
            windSpeed = 0
            return
        }
        
        // Store raw weather data
        self.weather = weather
        temperatureC = weather.current.tempC
        windSpeed = weather.current.windKph
        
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

struct WeatherView: View {
    @Environment(\.dependencies) private var dependencies
    @StateObject private var vm: WeatherViewModel
    @State private var showDetails = false
    @State private var animateWeatherIcon = false
    @State private var animateBackground = false
    
    init(viewModel: WeatherViewModel? = nil) {
        if let viewModel = viewModel {
            _vm = StateObject(wrappedValue: viewModel)
        } else {
            // Create ViewModel with injected dependencies
            let container = DependencyContainer.shared
            let vm = WeatherViewModel(
                weatherService: container.weatherService,
                locationService: container.locationService
            )
            _vm = StateObject(wrappedValue: vm)
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Dynamic animated background
                AnimatedBackgroundView(condition: vm.conditionText)
                    .animation(.easeInOut(duration: 2), value: vm.conditionText)
                
                // Floating particles effect
                ParticleEffectView()
                
                ScrollView {
                    VStack(spacing: 24) {
                        if vm.isLoading {
                            ModernLoadingView()
                        } else {
                            MainWeatherCard()
                            
                            HStack(spacing: 16) {
                                SunTimesCard()
                                WeatherMetricsCard()
                            }
                            
                            OutfitSuggestionCard()
                            
                            if showDetails {
                                WeatherChartCard()
                                    .transition(.asymmetric(
                                        insertion: .move(edge: .bottom).combined(with: .opacity),
                                        removal: .move(edge: .top).combined(with: .opacity)
                                    ))
                            }
                        }
                        
                        // Toggle details button
                        Button(action: {
                            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                showDetails.toggle()
                            }
                        }) {
                            HStack {
                                Text(showDetails ? "Hide Details" : "Show Details")
                                Image(systemName: showDetails ? "chevron.up" : "chevron.down")
                                    .rotationEffect(.degrees(showDetails ? 180 : 0))
                            }
                            .padding()
                            .background(.ultraThinMaterial, in: Capsule())
                        }
                        .foregroundStyle(.primary)
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                }
            }
        }
        .onAppear {
            vm.load()
            withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                animateWeatherIcon = true
            }
        }
        .refreshable {
            await vm.refresh()
        }
    }
    
    // MARK: - Main Weather Card
    @ViewBuilder
    private func MainWeatherCard() -> some View {
        VStack(spacing: 20) {
            // Location with animated appearance
            Text(vm.locationName)
                .font(.title2)
                .fontWeight(.medium)
                .foregroundStyle(.primary)
                .scaleEffect(animateWeatherIcon ? 1.05 : 1.0)
                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateWeatherIcon)
            
            // Weather icon (animated)
            WeatherIconView(condition: vm.conditionText)
                .scaleEffect(animateWeatherIcon ? 1.1 : 1.0)
                .rotationEffect(.degrees(animateWeatherIcon ? 5 : -5))
                .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: animateWeatherIcon)
            
            // Temperature with gradient text
            Text(vm.currentTemperature)
                .font(.system(size: 72, weight: .ultraLight, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .blue.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
            
            Text(vm.conditionText)
                .font(.title3)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
        }
        .padding(30)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
        )
        .scaleEffect(animateBackground ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: animateBackground)
        .onAppear {
            animateBackground = true
        }
    }
    
    // MARK: - Sun Times Card
    @ViewBuilder
    private func SunTimesCard() -> some View {
        VStack(spacing: 16) {
            Text("Sun Times")
                .font(.headline)
                .foregroundStyle(.primary)
            
            VStack(spacing: 12) {
                SunTimeRow(
                    title: "Sunrise",
                    time: vm.sunrise,
                    icon: "sunrise.fill",
                    color: .orange
                )
                
                SunTimeRow(
                    title: "Sunset",
                    time: vm.sunset,
                    icon: "sunset.fill",
                    color: .red
                )
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.1), radius: 15)
    }
    
    @ViewBuilder
    private func SunTimeRow(title: String, time: String, icon: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(time)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
            }
            
            Spacer()
        }
    }
    
    // MARK: - Weather Metrics Card
    @ViewBuilder
    private func WeatherMetricsCard() -> some View {
        VStack(spacing: 16) {
            Text("Feels Like")
                .font(.headline)
                .foregroundStyle(.primary)
            
            VStack(spacing: 8) {
                Text("22°")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                
                Text("Humidity 65%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.1), radius: 15)
    }
    
    // MARK: - Outfit Suggestion Card
    @ViewBuilder
    private func OutfitSuggestionCard() -> some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "tshirt.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)
                
                Text("What to Wear Today")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Spacer()
            }
            
            Text(outfitSuggestion())
                .font(.body)
                .multilineTextAlignment(.leading)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: .blue.opacity(0.2), radius: 20)
    }
    
    // MARK: - Weather Chart Card
    @ViewBuilder
    private func WeatherChartCard() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("24-Hour Forecast")
                .font(.headline)
                .foregroundStyle(.primary)
            
            // Mock hourly data for demonstration
            let hourlyData = generateMockHourlyData()
            
            Chart(hourlyData) { item in
                LineMark(
                    x: .value("Hour", item.hour),
                    y: .value("Temperature", item.temperature)
                )
                .foregroundStyle(.blue)
                .symbol(.circle)
                
                AreaMark(
                    x: .value("Hour", item.hour),
                    y: .value("Temperature", item.temperature)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue.opacity(0.3), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .frame(height: 200)
            .chartYScale(domain: 15...30)
            .chartXAxis {
                AxisMarks(values: .stride(by: 4)) { value in
                    AxisValueLabel {
                        if let hour = value.as(Int.self) {
                            Text("\(hour):00")
                                .font(.caption)
                        }
                    }
                }
            }
        }
        .padding(24)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.1), radius: 20)
    }
    
    // MARK: - Mock Data
    private struct HourlyWeatherData: Identifiable {
        let id = UUID()
        let hour: Int
        let temperature: Double
    }
    
    private func generateMockHourlyData() -> [HourlyWeatherData] {
        (0..<24).map { hour in
            HourlyWeatherData(hour: hour, temperature: Double.random(in: 18...28))
        }
    }
    
    // MARK: - Weather Icon View
    struct WeatherIconView: View {
        let condition: String
        @State private var animate = false
        
        var body: some View {
            Group {
                if condition.lowercased().contains("sun") || condition.lowercased().contains("clear") {
                    Image(systemName: "sun.max.fill")
                        .foregroundStyle(.yellow)
                } else if condition.lowercased().contains("cloud") {
                    Image(systemName: "cloud.fill")
                        .foregroundStyle(.gray)
                } else if condition.lowercased().contains("rain") {
                    Image(systemName: "cloud.rain.fill")
                        .foregroundStyle(.blue)
                } else if condition.lowercased().contains("snow") {
                    Image(systemName: "cloud.snow.fill")
                        .foregroundStyle(.white)
                } else {
                    Image(systemName: "sun.max.fill")
                        .foregroundStyle(.yellow)
                }
            }
            .font(.system(size: 60))
            .shadow(color: .black.opacity(0.2), radius: 10)
            .scaleEffect(animate ? 1.1 : 1.0)
            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animate)
            .onAppear {
                animate = true
            }
        }
    }
    
    // MARK: Animated Background
    struct AnimatedBackgroundView: View {
        let condition: String
        @State private var animateGradient = false
        
        var body: some View {
            Rectangle()
                .fill(backgroundGradient)
                .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: animateGradient)
                .onAppear {
                    animateGradient = true
                }
                .ignoresSafeArea()
        }
        
        private var backgroundGradient: LinearGradient {
            let colors: [Color] = {
                if condition.lowercased().contains("sun") || condition.lowercased().contains("clear") {
                    return [.orange.opacity(0.8), .yellow.opacity(0.6), .blue.opacity(0.4)]
                } else if condition.lowercased().contains("cloud") {
                    return [.gray.opacity(0.6), .blue.opacity(0.4), .purple.opacity(0.3)]
                } else if condition.lowercased().contains("rain") {
                    return [.blue.opacity(0.7), .gray.opacity(0.5), .black.opacity(0.3)]
                } else if condition.lowercased().contains("snow") {
                    return [.white.opacity(0.8), .blue.opacity(0.4), .purple.opacity(0.3)]
                } else {
                    return [.blue.opacity(0.6), .purple.opacity(0.4), .pink.opacity(0.3)]
                }
            }()
            
            return LinearGradient(
                colors: colors,
                startPoint: animateGradient ? .topLeading : .bottomTrailing,
                endPoint: animateGradient ? .bottomTrailing : .topLeading
            )
        }
    }
    
    // MARK: - Particle Effect
    struct ParticleEffectView: View {
        @State private var particles: [Particle] = []
        
        var body: some View {
            ZStack {
                ForEach(particles, id: \.id) { particle in
                    Circle()
                        .fill(.white.opacity(0.3))
                        .frame(width: particle.size, height: particle.size)
                        .position(x: particle.x, y: particle.y)
                        .animation(.linear(duration: particle.duration).repeatForever(autoreverses: false), value: particle.y)
                }
            }
            .onAppear {
                generateParticles()
            }
        }
        
        private func generateParticles() {
            particles = (0..<20).map { _ in
                Particle(
                    id: UUID(),
                    x: Double.random(in: 0...UIScreen.main.bounds.width),
                    y: Double.random(in: -100...UIScreen.main.bounds.height),
                    size: Double.random(in: 2...6),
                    duration: Double.random(in: 5...15)
                )
            }
        }
        
        struct Particle {
            let id: UUID
            let x: Double
            var y: Double
            let size: Double
            let duration: Double
        }
    }
    
    // MARK: - Modern Loading View
    @ViewBuilder
    private func ModernLoadingView() -> some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .stroke(.ultraThinMaterial, lineWidth: 8)
                    .frame(width: 80, height: 80)
                
                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(.blue, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: animateWeatherIcon)
            }
            
            VStack(spacing: 8) {
                Text("Loading Weather Data...")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Text("Getting your location and current conditions")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(40)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
    }
    
    // MARK: - Helper Functions
    private func outfitSuggestion() -> String {
        guard let tempValue = Double(vm.currentTemperature.replacingOccurrences(of: "°", with: "")) else {
            return "Unable to determine outfit recommendation."
        }
        
        let condition = vm.conditionText.lowercased()
        
        if condition.contains("rain") {
            return "🌧️ It's rainy today! Wear a waterproof jacket and bring an umbrella. Don't forget waterproof shoes."
        } else if condition.contains("snow") {
            return "❄️ Snow expected! Bundle up with a heavy coat, warm gloves, and insulated boots. Layer up!"
        } else if tempValue <= 10 {
            return "🧥 Quite cold today! Wear a warm coat, scarf, and boots. Consider thermal layers underneath."
        } else if tempValue <= 20 {
            return "😎 Cool weather ahead! A light jacket or sweater will keep you comfortable."
        } else if tempValue <= 28 {
            return "🌤️ Perfect weather! A t-shirt or light blouse will be just right for today."
        } else {
            return "☀️ Hot day ahead! Light, breathable clothing and sun protection recommended. Stay hydrated!"
        }
    }
}

 

// MARK: - Enhanced Widget
struct EnhancedWeatherWidget: View {
    @StateObject private var vm: WeatherViewModel
    @State private var animate = false
    
    init(viewModel: WeatherViewModel? = nil) {
        if let viewModel = viewModel {
            _vm = StateObject(wrappedValue: viewModel)
        } else {
            // Create ViewModel with injected dependencies
            let container = DependencyContainer.shared
            let vm = WeatherViewModel(
                weatherService: container.weatherService,
                locationService: container.locationService
            )
            _vm = StateObject(wrappedValue: vm)
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(vm.currentTemperature)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.primary, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text(vm.locationName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                CompactSunTime(time: vm.sunrise, icon: "sunrise.fill", color: .orange)
                CompactSunTime(time: vm.sunset, icon: "sunset.fill", color: .red)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        .scaleEffect(animate ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animate)
        .onAppear {
            loadWeatherData()
            animate = true
        }
    }
    
    @ViewBuilder
    private func CompactSunTime(time: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
            
            Text(time)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundStyle(.primary)
        }
    }
    
    private func loadWeatherData() {
        vm.load()
    }
}

#Preview {
    NavigationView {
        WeatherView()
            .navigationBarHidden(true)
    }
}

#Preview("Widget") {
    EnhancedWeatherWidget()
        .padding()
}
