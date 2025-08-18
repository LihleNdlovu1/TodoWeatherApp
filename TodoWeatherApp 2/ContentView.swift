//
//  ContentView.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        NavigationStack {
            TaskListView()
            WeatherView(weatherService: <#WeatherService#>)
        }
    }
}

#Preview {
    ContentView()
}
