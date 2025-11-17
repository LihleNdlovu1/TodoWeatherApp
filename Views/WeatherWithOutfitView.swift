//
//  WeatherWithOutfitView.swift
//  TodoWeatherApp
//
//  Enhanced weather view with AI-based outfit suggestions
//

import SwiftUI
import Combine

struct WeatherWithOutfitView: View {
    @StateObject private var vm: WeatherViewModel
    @State private var showOutfitDetails = false
    
    private let outfitService = OutfitSuggestionService()
    
    init(viewModel: WeatherViewModel? = nil) {
        if let viewModel = viewModel {
            _vm = StateObject(wrappedValue: viewModel)
        } else {
            let container = DependencyContainer.shared
            let vm = WeatherViewModel(
                weatherService: container.weatherService,
                locationService: container.locationService
            )
            _vm = StateObject(wrappedValue: vm)
        }
    }
    
    private var outfitSuggestion: OutfitSuggestion? {
        guard vm.weather != nil else { return nil }
        return outfitService.generateOutfitSuggestion(
            temperature: vm.temperatureC,
            condition: vm.conditionText,
            windSpeed: vm.windSpeed
        )
    }
    
    var body: some View {
        ZStack {
            // Dark background
            Color.black.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Weather")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                            Text(vm.locationName)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        Button(action: { Task { await vm.refresh() } }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.title3)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Current Weather Card
                    CurrentWeatherCard(
                        temperature: vm.currentTemperature,
                        condition: vm.conditionText,
                        icon: vm.conditionIcon,
                        sunrise: vm.sunrise,
                        sunset: vm.sunset
                    )
                    .padding(.horizontal, 20)
                    
                    // Outfit Suggestion Card
                    if let outfit = outfitSuggestion {
                        OutfitSuggestionCard(
                            outfit: outfit,
                            showDetails: $showOutfitDetails
                        )
                        .padding(.horizontal, 20)
                    }
                    
                    // Loading State
                    if vm.isLoading {
                        ProgressView()
                            .tint(.white)
                            .padding()
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            vm.load()
        }
        .sheet(isPresented: $showOutfitDetails) {
            if let outfit = outfitSuggestion {
                OutfitDetailsSheet(outfit: outfit)
            }
        }
    }
}

// MARK: - Current Weather Card

struct CurrentWeatherCard: View {
    let temperature: String
    let condition: String
    let icon: String
    let sunrise: String
    let sunset: String
    
    var body: some View {
        VStack(spacing: 20) {
            // Temperature Display
            HStack(alignment: .top, spacing: 8) {
                Text(temperature)
                    .font(.system(size: 72, weight: .thin))
                    .foregroundColor(.white)
                
                if !icon.isEmpty {
                    AsyncImage(url: URL(string: "https:\(icon)")) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        Image(systemName: "cloud.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                    }
                    .frame(width: 60, height: 60)
                }
            }
            
            Text(condition)
                .font(.title3)
                .foregroundColor(.gray)
            
            Divider()
                .background(Color.white.opacity(0.2))
            
            // Sun Times
            HStack(spacing: 40) {
                SunTimeView(time: sunrise, icon: "sunrise.fill", label: "Sunrise", color: .orange)
                SunTimeView(time: sunset, icon: "sunset.fill", label: "Sunset", color: .red)
            }
        }
        .padding(24)
        .background(Color(white: 0.12))
        .cornerRadius(20)
    }
}

struct SunTimeView: View {
    let time: String
    let icon: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(time)
                .font(.headline)
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}

// MARK: - Outfit Suggestion Card

struct OutfitSuggestionCard: View {
    let outfit: OutfitSuggestion
    @Binding var showDetails: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("👔 Outfit Suggestion")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: { showDetails = true }) {
                    Text("Details")
                        .font(.subheadline)
                        .foregroundColor(Color(red: 0.8, green: 0.9, blue: 0.4))
                }
            }
            
            // Advice
            Text(outfit.formattedAdvice)
                .font(.subheadline)
                .foregroundColor(.white)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(white: 0.2))
                .cornerRadius(12)
            
            // Quick Items Preview
            VStack(alignment: .leading, spacing: 8) {
                Text("Recommended:")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(outfit.clothing.prefix(3), id: \.self) { item in
                            OutfitItemChip(item: item)
                        }
                        if outfit.clothing.count > 3 {
                            Text("+\(outfit.clothing.count - 3) more")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(white: 0.2))
                                .cornerRadius(16)
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color(red: 0.8, green: 0.9, blue: 0.4).opacity(0.1), Color(white: 0.12)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(red: 0.8, green: 0.9, blue: 0.4).opacity(0.3), lineWidth: 1)
        )
    }
}

struct OutfitItemChip: View {
    let item: String
    
    var body: some View {
        Text(item)
            .font(.caption)
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(white: 0.2))
            .cornerRadius(16)
    }
}

// MARK: - Outfit Details Sheet

struct OutfitDetailsSheet: View {
    @Environment(\.dismiss) var dismiss
    let outfit: OutfitSuggestion
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text(outfit.emoji)
                                .font(.system(size: 60))
                            
                            Text("Outfit Recommendation")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            Text("\(Int(outfit.temperature))°C • \(outfit.weatherCondition)")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        
                        // Advice
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Weather Advice")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Text(outfit.advice)
                                .font(.body)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(white: 0.15))
                                .cornerRadius(12)
                        }
                        
                        // Clothing
                        OutfitSection(
                            title: "Clothing",
                            items: outfit.clothing,
                            icon: "tshirt.fill",
                            color: .blue
                        )
                        
                        // Accessories
                        if !outfit.accessories.isEmpty {
                            OutfitSection(
                                title: "Accessories",
                                items: outfit.accessories,
                                icon: "bag.fill",
                                color: .orange
                            )
                        }
                        
                        // Footwear
                        OutfitSection(
                            title: "Footwear",
                            items: [outfit.footwear],
                            icon: "figure.walk",
                            color: .green
                        )
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}

struct OutfitSection: View {
    let title: String
    let items: [String]
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(items, id: \.self) { item in
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(color)
                            .font(.caption)
                        Text(item)
                            .foregroundColor(.white)
                        Spacer()
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(Color(white: 0.15))
                    .cornerRadius(8)
                }
            }
        }
    }
}

#Preview {
    WeatherWithOutfitView()
}
