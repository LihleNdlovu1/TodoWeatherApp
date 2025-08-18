//
//  TodoWeatherAppApp.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//

import SwiftUI
import SwiftData

@main
struct TodoWeatherAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: TaskModel.self)
        }
    }
}
