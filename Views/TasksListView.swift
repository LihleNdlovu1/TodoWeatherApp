//
//  TasksListView.swift
//  TodoWeatherApp
//
//  Modern dark-themed task list inspired by PersonaPulse design
//

import SwiftUI
import SwiftData

// MARK: - TaskListViewModel (MVVM Pattern)

/// TaskListViewModel - Handles task list operations
/// Single Responsibility: Task management logic
final class TaskListViewModel: ObservableObject {
    @Published var errorMessage: String?
    
    func toggle(_ task: TaskModel, context: ModelContext) {
        task.isCompleted.toggle()
        do { try context.save() } catch { errorMessage = error.localizedDescription }
    }
    
    func delete(_ tasks: [TaskModel], at offsets: IndexSet, context: ModelContext) {
        for index in offsets { context.delete(tasks[index]) }
        do { try context.save() } catch { errorMessage = error.localizedDescription }
    }
}

struct TasksListView: View {
    @Environment(\.modelContext) private var context
    @Query private var tasks: [TaskModel]
    @State private var showingAddTask = false
    @State private var searchText = ""
    @StateObject private var viewModel = TaskListViewModel()
    
    private var incompleteTasks: [TaskModel] {
        let filtered = tasks.filter { !$0.isCompleted }
        if searchText.isEmpty {
            return filtered
        }
        return filtered.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
    }
    
    private var completedTasks: [TaskModel] {
        tasks.filter { $0.isCompleted }
    }
    
    private var progressPercentage: Double {
        guard !tasks.isEmpty else { return 0 }
        return Double(completedTasks.count) / Double(tasks.count) * 100
    }
    
    var body: some View {
        ZStack {
            // Dark background
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("PersonaPulse")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Button(action: {}) {
                        Image(systemName: "bell")
                            .font(.title3)
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 20)
                
                // Search Bar
                HStack(spacing: 12) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        
                        TextField("Search tasks...", text: $searchText)
                            .foregroundColor(.white)
                    }
                    .padding(12)
                    .background(Color(white: 0.15))
                    .cornerRadius(12)
                    
                    Button(action: {}) {
                        Image(systemName: "line.3.horizontal.decrease")
                            .foregroundColor(.white)
                            .font(.title3)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                
                // Content
                ScrollView {
                    VStack(spacing: 20) {
                        // Task Progress Card
                        ModernTaskProgressCard(
                            inProgress: incompleteTasks.count,
                            completed: completedTasks.count,
                            percentage: progressPercentage
                        )
                        .padding(.horizontal, 20)
                        
                        // In Progress Section
                        if !incompleteTasks.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("In Progress")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(red: 0.8, green: 0.9, blue: 0.4))
                                    .padding(.horizontal, 20)
                                
                                ForEach(Array(incompleteTasks.enumerated()), id: \.element.id) { index, task in
                                    EnhancedTaskCard(
                                        task: task,
                                        borderColor: task.isOverdue ? .purple : (index % 2 == 0 ? Color.orange : Color.teal),
                                        onToggle: { toggleTask(task) },
                                        onDelete: { deleteTask(task) }
                                    )
                                    .padding(.horizontal, 20)
                                }
                            }
                        }
                        
                        // Completed Section
                        if !completedTasks.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Completed")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.gray)
                                    .padding(.horizontal, 20)
                                
                                ForEach(completedTasks) { task in
                                    EnhancedTaskCard(
                                        task: task,
                                        borderColor: Color.green.opacity(0.5),
                                        onToggle: { toggleTask(task) },
                                        onDelete: { deleteTask(task) }
                                    )
                                    .padding(.horizontal, 20)
                                }
                            }
                        }
                        
                        // Empty State
                        if tasks.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "checkmark.circle")
                                    .font(.system(size: 60))
                                    .foregroundColor(.gray)
                                
                                Text("No tasks yet")
                                    .font(.title3)
                                    .foregroundColor(.gray)
                                
                                Text("Tap + to create your first task")
                                    .font(.subheadline)
                                    .foregroundColor(.gray.opacity(0.7))
                            }
                            .padding(.top, 60)
                        }
                    }
                    .padding(.bottom, 100)
                }
            }
            
            // Modern Bottom Navigation
            VStack {
                Spacer()
                ModernBottomNavigation(onAddTask: { showingAddTask = true })
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showingAddTask) {
            AddTaskView()
        }
    }
    
    private func toggleTask(_ task: TaskModel) {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            viewModel.toggle(task, context: context)
        }
    }
    
    private func deleteTask(_ task: TaskModel) {
        withAnimation {
            context.delete(task)
            try? context.save()
        }
    }
}

// MARK: - Task Progress Card

struct ModernTaskProgressCard: View {
    let inProgress: Int
    let completed: Int
    let percentage: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Task Progress")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("In Progress")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("\(inProgress) tasks")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 0.8, green: 0.9, blue: 0.4))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Completed")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("\(completed) tasks")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.green)
                }
            }
            
            // Progress Bar
            VStack(alignment: .leading, spacing: 8) {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(white: 0.2))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.green)
                            .frame(width: geometry.size.width * CGFloat(percentage / 100), height: 8)
                    }
                }
                .frame(height: 8)
                
                Text("\(Int(percentage))% Complete")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(20)
        .background(Color(white: 0.12))
        .cornerRadius(16)
    }
}

// MARK: - Enhanced Task Card

struct EnhancedTaskCard: View {
    let task: TaskModel
    let borderColor: Color
    let onToggle: () -> Void
    let onDelete: () -> Void
    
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
                        .strikethrough(task.isCompleted)
                    
                    if task.isOverdue {
                        Text("⚠️ Overdue")
                            .font(.caption)
                            .foregroundColor(.purple)
                    }
                }
                
                Spacer()
                
                Button(action: { showMenu.toggle() }) {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(90))
                }
                .confirmationDialog("Task Actions", isPresented: $showMenu) {
                    Button(task.isCompleted ? "Mark Incomplete" : "Mark Complete", action: onToggle)
                    Button("Delete", role: .destructive, action: onDelete)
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
                    Text(dueDate, style: .date)
                        .font(.caption)
                    Text(dueDate, style: .time)
                        .font(.caption)
                }
                .foregroundColor(task.isOverdue ? .purple : .gray)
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
                
                // Recurrence Badge
                if task.recurrence != .none {
                    HStack(spacing: 4) {
                        Image(systemName: "repeat")
                            .font(.caption2)
                        Text(task.recurrence.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.2))
                    .cornerRadius(8)
                }
                
                Spacer()
                
                // Checkbox
                Button(action: onToggle) {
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
                .stroke(borderColor, lineWidth: 2)
        )
    }
}

// MARK: - Modern Task Card (Legacy)

struct ModernTaskCard: View {
    let task: TaskModel
    let borderColor: Color
    let onToggle: () -> Void
    let onDelete: () -> Void
    
    @State private var showMenu = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(task.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .strikethrough(task.isCompleted)
                
                Spacer()
                
                Button(action: { showMenu.toggle() }) {
                    Image(systemName: "ellipsis")
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(90))
                }
                .confirmationDialog("Task Actions", isPresented: $showMenu) {
                    Button("Complete", action: onToggle)
                    Button("Delete", role: .destructive, action: onDelete)
                }
            }
            
            if !task.detail.isEmpty {
                Text(task.detail)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
            
            HStack(spacing: 8) {
                // Priority Badge
                PriorityBadge(priority: task.priorityRaw)
                
                // Status Badge
                if !task.isCompleted {
                    StatusBadge(text: "Getting Started", color: .blue)
                }
                
                Spacer()
                
                // Checkbox
                Button(action: onToggle) {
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
                .stroke(borderColor, lineWidth: 2)
        )
    }
}

// MARK: - Priority Badge

struct PriorityBadge: View {
    let priority: String
    
    private var color: Color {
        switch priority.lowercased() {
        case "high": return .red
        case "medium": return .orange
        default: return .blue
        }
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "flag.fill")
                .font(.caption2)
            Text(priority)
                .font(.caption)
                .fontWeight(.medium)
        }
        .foregroundColor(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.2))
        .cornerRadius(8)
    }
}

// MARK: - Status Badge

struct StatusBadge: View {
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "person.fill")
                .font(.caption2)
            Text(text)
                .font(.caption)
                .fontWeight(.medium)
        }
        .foregroundColor(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.2))
        .cornerRadius(8)
    }
}

// MARK: - Modern Bottom Navigation

struct ModernBottomNavigation: View {
    let onAddTask: () -> Void
    @State private var selectedTab = 0
    
    var body: some View {
        HStack(spacing: 0) {
            NavButton(icon: "house.fill", isSelected: selectedTab == 0) {
                selectedTab = 0
            }
            
            NavButton(icon: "clock.fill", isSelected: selectedTab == 1) {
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
            
            NavButton(icon: "gearshape.fill", isSelected: selectedTab == 2) {
                selectedTab = 2
            }
            
            NavButton(icon: "chart.bar.fill", isSelected: selectedTab == 3) {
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
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(isSelected ? Color(red: 0.8, green: 0.9, blue: 0.4) : .gray)
                .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    TasksListView()
        .modelContainer(for: TaskModel.self)
}
