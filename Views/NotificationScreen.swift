//
//  NotificationScreen.swift
//  TodoWeatherApp
//
//  Notification screen with Today and Overdue tabs
//

import SwiftUI
import SwiftData

struct NotificationScreen: View {
    @Query private var allTasks: [TaskModel]
    @State private var selectedTab = 0
    
    private var todayTasks: [TaskModel] {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        return allTasks.filter { task in
            guard !task.isCompleted, let dueDate = task.dueDate else { return false }
            return dueDate >= today && dueDate < tomorrow
        }
    }
    
    private var overdueTasks: [TaskModel] {
        return allTasks.filter { $0.isOverdue }
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Notifications")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 20)
                
                // Tab Selector
                HStack(spacing: 0) {
                    TabButton(
                        title: "Today",
                        count: todayTasks.count,
                        isSelected: selectedTab == 0,
                        action: { selectedTab = 0 }
                    )
                    
                    TabButton(
                        title: "Overdue",
                        count: overdueTasks.count,
                        isSelected: selectedTab == 1,
                        action: { selectedTab = 1 }
                    )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                
                // Content
                if selectedTab == 0 {
                    TodayTasksView(tasks: todayTasks)
                } else {
                    OverdueTasksView(tasks: overdueTasks)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Tab Button

struct TabButton: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.headline)
                    
                    if count > 0 {
                        Text("\(count)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color(red: 0.8, green: 0.9, blue: 0.4))
                            .clipShape(Capsule())
                    }
                }
                .foregroundColor(isSelected ? .white : .gray)
                
                Rectangle()
                    .fill(isSelected ? Color(red: 0.8, green: 0.9, blue: 0.4) : Color.clear)
                    .frame(height: 3)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Today Tasks View

struct TodayTasksView: View {
    let tasks: [TaskModel]
    @Environment(\.modelContext) private var context
    
    var body: some View {
        if tasks.isEmpty {
            EmptyNotificationView(
                icon: "checkmark.circle",
                title: "All caught up!",
                message: "Relax, you don't have a task due today"
            )
        } else {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(tasks) { task in
                        NotificationTaskCard(task: task, context: context)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
    }
}

// MARK: - Overdue Tasks View

struct OverdueTasksView: View {
    let tasks: [TaskModel]
    @Environment(\.modelContext) private var context
    
    var body: some View {
        if tasks.isEmpty {
            EmptyNotificationView(
                icon: "checkmark.circle",
                title: "No overdue tasks!",
                message: "Great job staying on top of your tasks"
            )
        } else {
            ScrollView {
                VStack(spacing: 16) {
                    ForEach(tasks) { task in
                        NotificationTaskCard(task: task, context: context, isOverdue: true)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
    }
}

// MARK: - Notification Task Card

struct NotificationTaskCard: View {
    let task: TaskModel
    let context: ModelContext
    var isOverdue: Bool = false
    
    @State private var showMenu = false
    
    private var priorityColor: Color {
        switch task.effectivePriority {
        case .low: return .blue
        case .medium: return .orange
        case .high: return .red
        case .overdue: return .purple
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    if isOverdue {
                        Text("⚠️ Overdue")
                            .font(.caption)
                            .foregroundColor(.purple)
                            .fontWeight(.bold)
                    }
                }
                
                Spacer()
                
                Button(action: { showMenu.toggle() }) {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(90))
                }
                .confirmationDialog("Task Actions", isPresented: $showMenu) {
                    Button("Mark Complete") { toggleTask() }
                    Button("Delete", role: .destructive) { deleteTask() }
                }
            }
            
            if !task.detail.isEmpty {
                Text(task.detail)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
            
            // Due Date
            if let dueDate = task.dueDate {
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.caption2)
                    Text("Due: \(dueDate, style: .date)")
                        .font(.caption)
                    Text("at \(dueDate, style: .time)")
                        .font(.caption)
                }
                .foregroundColor(isOverdue ? .purple : Color(red: 0.8, green: 0.9, blue: 0.4))
                .fontWeight(.medium)
            }
            
            HStack(spacing: 8) {
                // Priority Badge
                HStack(spacing: 4) {
                    Image(systemName: "flag.fill")
                        .font(.caption2)
                    Text(task.effectivePriority.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(priorityColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(priorityColor.opacity(0.2))
                .cornerRadius(8)
                
                // Category Badge
                HStack(spacing: 4) {
                    Image(systemName: task.category.icon)
                        .font(.caption2)
                    Text(task.category.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(.blue)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.blue.opacity(0.2))
                .cornerRadius(8)
                
                Spacer()
                
                // Quick Complete Button
                Button(action: toggleTask) {
                    Image(systemName: task.isCompleted ? "checkmark.square.fill" : "square")
                        .font(.title3)
                        .foregroundColor(task.isCompleted ? .green : .gray)
                }
            }
        }
        .padding(16)
        .background(Color(white: 0.12))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isOverdue ? Color.purple : Color(red: 0.8, green: 0.9, blue: 0.4), lineWidth: 2)
        )
    }
    
    private func toggleTask() {
        withAnimation {
            if task.isCompleted {
                task.uncomplete()
            } else {
                task.complete()
            }
            try? context.save()
        }
    }
    
    private func deleteTask() {
        withAnimation {
            context.delete(task)
            try? context.save()
        }
    }
}

// MARK: - Empty State

struct EmptyNotificationView: View {
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

#Preview {
    NotificationScreen()
        .modelContainer(for: TaskModel.self)
}
