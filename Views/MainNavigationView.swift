//
//  MainNavigationView.swift
//  TodoWeatherApp
//
//  Main navigation container with all app features
//

import SwiftUI

struct MainNavigationView: View {
    @State private var selectedTab = 0
    @State private var showAddTask = false
    
    var body: some View {
        ZStack {
            // Content based on selected tab
            Group {
                switch selectedTab {
                case 0:
                    TasksListView()
                case 1:
                    WeatherWithOutfitView()
                case 2:
                    AnalyticsDashboardView()
                case 3:
                    ProfileView()
                default:
                    TasksListView()
                }
            }
            
            // Bottom Navigation
            VStack {
                Spacer()
                EnhancedBottomNavigation(
                    selectedTab: $selectedTab,
                    onAddTask: { showAddTask = true }
                )
            }
        }
        .sheet(isPresented: $showAddTask) {
            EnhancedAddTaskView()
        }
    }
}

// MARK: - Enhanced Bottom Navigation

struct EnhancedBottomNavigation: View {
    @Binding var selectedTab: Int
    let onAddTask: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            NavButton(
                icon: "list.bullet",
                label: "Tasks",
                isSelected: selectedTab == 0
            ) {
                selectedTab = 0
            }
            
            NavButton(
                icon: "cloud.sun.fill",
                label: "Weather",
                isSelected: selectedTab == 1
            ) {
                selectedTab = 1
            }
            
            // Center FAB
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
            
            NavButton(
                icon: "chart.bar.fill",
                label: "Analytics",
                isSelected: selectedTab == 2
            ) {
                selectedTab = 2
            }
            
            NavButton(
                icon: "person.fill",
                label: "Profile",
                isSelected: selectedTab == 3
            ) {
                selectedTab = 3
            }
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(Color(white: 0.12))
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }
}

struct NavButton: View {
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
    MainNavigationView()
        .modelContainer(for: TaskModel.self)
}
