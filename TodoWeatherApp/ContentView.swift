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
        TabView {
            TaskListView()
                .tabItem { Label("Tasks", systemImage: "list.bullet") }
            WeatherView()  
                .tabItem { Label("Weather", systemImage: "cloud.sun") }
            MyDayView()
                   .tabItem { Label("Day", systemImage: "text.rectangle.page")}
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.bust")}
 
//          CalenderView()
//                .tabItem { Label("Calender", systemImage: "calendar")}
//          HabitView()
//                .tabItem { Label("Habit", systemImage: "h.square.fill")}
//            ArchivementsView()
//                .TabItem {Label("Achivements", systemImage: "")}
            
//
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: TaskModel.self)
}
