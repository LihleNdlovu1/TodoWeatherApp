//
//  ContentView.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    @State private var selectedTab = 0
    @State private var showAddTask = false
    
    var body: some View {
        if !hasSeenWelcome {
            WelcomeScreen()
        } else {
            ZStack {
                // Content based on selected tab
                Group {
                    switch selectedTab {
                    case 0:
                        TasksListView() // Dashboard
                    case 1:
                        HistoryScreen() // History
                    case 2:
                        NotificationScreen() // Notifications (center will be Add button)
                    case 3:
                        WeatherView() // Weather
                    case 4:
                        AnalyticsDashboardView() // Analytics
                    default:
                        TasksListView()
                    }
                }
                
                // Bottom Navigation
                VStack {
                    Spacer()
                    PersonaPulseBottomNav(selectedTab: $selectedTab, onAddTask: { showAddTask = true })
                }
            }
            .sheet(isPresented: $showAddTask) {
                AddTaskView()
            }
        }
    }
}

struct PersonaPulseBottomNav: View {
    @Binding var selectedTab: Int
    let onAddTask: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            NavTabButton(icon: "house.fill", label: "Dashboard", isSelected: selectedTab == 0) { selectedTab = 0 }
            NavTabButton(icon: "clock.fill", label: "History", isSelected: selectedTab == 1) { selectedTab = 1 }
            
            // Center Add Button
            Button(action: onAddTask) {
                Image(systemName: "plus")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .frame(width: 56, height: 56)
                    .background(Color(red: 0.8, green: 0.9, blue: 0.4))
                    .clipShape(Circle())
                    .shadow(color: Color(red: 0.8, green: 0.9, blue: 0.4).opacity(0.5), radius: 10, y: 5)
            }
            .offset(y: -10)
            
            NavTabButton(icon: "cloud.sun.fill", label: "Weather", isSelected: selectedTab == 3) { selectedTab = 3 }
            NavTabButton(icon: "chart.bar.fill", label: "Analytics", isSelected: selectedTab == 4) { selectedTab = 4 }
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 30).fill(Color(white: 0.12)))
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }
}

struct NavTabButton: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(label)
                    .font(.caption2)
            }
            .foregroundColor(isSelected ? Color(red: 0.8, green: 0.9, blue: 0.4) : .gray)
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: TaskModel.self)
}
