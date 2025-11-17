//
//  OutfitSuggestionService.swift
//  TodoWeatherApp
//
//  AI-based outfit suggestion service based on weather conditions
//  Follows SRP - Single responsibility: Generating outfit recommendations
//

import Foundation

// MARK: - Models

struct OutfitSuggestion {
    let clothing: [String]
    let accessories: [String]
    let footwear: String
    let advice: String
    let weatherCondition: String
    let temperature: Double
}

// MARK: - Protocol

protocol OutfitSuggestionServiceProtocol {
    func generateOutfitSuggestion(temperature: Double, condition: String, windSpeed: Double?) -> OutfitSuggestion
}

// MARK: - Implementation

final class OutfitSuggestionService: OutfitSuggestionServiceProtocol {
    
    func generateOutfitSuggestion(temperature: Double, condition: String, windSpeed: Double? = nil) -> OutfitSuggestion {
        let tempC = temperature
        let isWindy = (windSpeed ?? 0) > 20
        let conditionLower = condition.lowercased()
        
        // Determine outfit based on temperature and conditions
        if tempC < 0 {
            return coldWeatherOutfit(temperature: tempC, condition: conditionLower, isWindy: isWindy)
        } else if tempC < 10 {
            return coolWeatherOutfit(temperature: tempC, condition: conditionLower, isWindy: isWindy)
        } else if tempC < 20 {
            return mildWeatherOutfit(temperature: tempC, condition: conditionLower, isWindy: isWindy)
        } else if tempC < 30 {
            return warmWeatherOutfit(temperature: tempC, condition: conditionLower, isWindy: isWindy)
        } else {
            return hotWeatherOutfit(temperature: tempC, condition: conditionLower, isWindy: isWindy)
        }
    }
    
    // MARK: - Private Outfit Generators
    
    private func coldWeatherOutfit(temperature: Double, condition: String, isWindy: Bool) -> OutfitSuggestion {
        var clothing = ["Heavy winter coat", "Thermal underwear", "Thick sweater", "Warm pants"]
        var accessories = ["Scarf", "Gloves", "Beanie", "Warm socks"]
        let footwear = "Insulated winter boots"
        var advice = "Bundle up! It's freezing outside. Layer up to stay warm."
        
        if condition.contains("snow") {
            clothing.append("Waterproof outer layer")
            accessories.append("Snow goggles")
            advice += " Watch out for snow and ice."
        }
        
        if isWindy {
            clothing.append("Windproof jacket")
            accessories.append("Face mask")
            advice += " Strong winds will make it feel even colder."
        }
        
        return OutfitSuggestion(
            clothing: clothing,
            accessories: accessories,
            footwear: footwear,
            advice: advice,
            weatherCondition: condition,
            temperature: temperature
        )
    }
    
    private func coolWeatherOutfit(temperature: Double, condition: String, isWindy: Bool) -> OutfitSuggestion {
        let clothing = ["Medium jacket or coat", "Long-sleeve shirt", "Jeans or pants"]
        var accessories = ["Light scarf"]
        var footwear = "Closed-toe shoes or boots"
        var advice = "Cool weather ahead. A jacket should keep you comfortable."
        
        if condition.contains("rain") || condition.contains("drizzle") {
            accessories.append("Rain jacket")
            accessories.append("Umbrella")
            footwear = "Waterproof boots"
            advice += " Don't forget your umbrella!"
        }
        
        if isWindy {
            accessories.append("Windbreaker")
            advice += " It's a bit windy, so layer up."
        }
        
        return OutfitSuggestion(
            clothing: clothing,
            accessories: accessories,
            footwear: footwear,
            advice: advice,
            weatherCondition: condition,
            temperature: temperature
        )
    }
    
    private func mildWeatherOutfit(temperature: Double, condition: String, isWindy: Bool) -> OutfitSuggestion {
        var clothing = ["Light jacket or cardigan", "T-shirt or blouse", "Jeans or casual pants"]
        var accessories: [String] = []
        let footwear = "Sneakers or casual shoes"
        var advice = "Perfect weather! Light layers should be comfortable."
        
        if condition.contains("rain") {
            clothing.append("Light rain jacket")
            accessories.append("Compact umbrella")
            advice += " There might be some rain, so bring an umbrella."
        }
        
        if condition.contains("sun") || condition.contains("clear") {
            accessories.append("Sunglasses")
            advice += " Enjoy the pleasant weather!"
        }
        
        if isWindy {
            clothing.append("Light windbreaker")
        }
        
        return OutfitSuggestion(
            clothing: clothing,
            accessories: accessories,
            footwear: footwear,
            advice: advice,
            weatherCondition: condition,
            temperature: temperature
        )
    }
    
    private func warmWeatherOutfit(temperature: Double, condition: String, isWindy: Bool) -> OutfitSuggestion {
        let clothing = ["Light t-shirt", "Shorts or light pants", "Breathable fabrics"]
        var accessories = ["Sunglasses", "Light hat or cap"]
        let footwear = "Sandals or breathable sneakers"
        var advice = "Warm day ahead! Dress light and stay hydrated."
        
        if condition.contains("sun") || condition.contains("clear") {
            accessories.append("Sunscreen (SPF 30+)")
            advice += " Don't forget sun protection!"
        }
        
        if condition.contains("rain") {
            accessories.append("Light rain poncho")
            advice += " Possible rain, but it'll be warm."
        }
        
        return OutfitSuggestion(
            clothing: clothing,
            accessories: accessories,
            footwear: footwear,
            advice: advice,
            weatherCondition: condition,
            temperature: temperature
        )
    }
    
    private func hotWeatherOutfit(temperature: Double, condition: String, isWindy: Bool) -> OutfitSuggestion {
        let clothing = ["Light, breathable t-shirt", "Shorts", "Moisture-wicking fabrics"]
        var accessories = ["Wide-brim hat", "Sunglasses", "Sunscreen (SPF 50+)", "Water bottle"]
        let footwear = "Open-toe sandals or breathable shoes"
        var advice = "It's hot! Stay cool, hydrated, and avoid prolonged sun exposure."
        
        if condition.contains("sun") || condition.contains("clear") {
            accessories.append("Cooling towel")
            advice += " Seek shade during peak hours (11am-3pm)."
        }
        
        if temperature > 35 {
            advice = "⚠️ Extreme heat! Limit outdoor activities. Stay indoors if possible and drink plenty of water."
            accessories.append("Electrolyte drinks")
        }
        
        return OutfitSuggestion(
            clothing: clothing,
            accessories: accessories,
            footwear: footwear,
            advice: advice,
            weatherCondition: condition,
            temperature: temperature
        )
    }
}

// MARK: - Outfit Suggestion Extensions

extension OutfitSuggestion {
    var emoji: String {
        if temperature < 0 { return "🥶" }
        else if temperature < 10 { return "🧥" }
        else if temperature < 20 { return "👕" }
        else if temperature < 30 { return "☀️" }
        else { return "🔥" }
    }
    
    var allItems: [String] {
        return clothing + accessories + [footwear]
    }
    
    var formattedAdvice: String {
        return "\(emoji) \(advice)"
    }
}
