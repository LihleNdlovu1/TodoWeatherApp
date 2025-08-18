//
//  TodoWeatherAppApp.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//

import SwiftUI

@main
struct TodoWeatherAppApp: App {
    var body: some Scene {
        WindowGroup {
            TaskListView()
                .modelContainer(for: TaskModel.self)
        }
    }
}
