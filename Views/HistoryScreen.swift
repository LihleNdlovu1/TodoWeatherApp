//
//  HistoryScreen.swift
//  TodoWeatherApp
//
//  History screen showing completed tasks archive
//

import SwiftUI
import SwiftData

struct HistoryScreen: View {
    @Query(filter: #Predicate<TaskModel> { $0.isCompleted })
    private var completedTasks: [TaskModel]
    
    @State private var searchText = ""
    @State private var selectedPriority: TaskPriority? = nil
    @State private var showFilterMenu = false
    
    private var filteredTasks: [TaskModel] {
        var tasks = completedTasks
        
        // Search filter
        if !searchText.isEmpty {
            tasks = tasks.filter { task in
                task.title.localizedCaseInsensitiveContains(searchText) ||
                task.detail.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Priority filter
        if let priority = selectedPriority {
            tasks = tasks.filter { $0.priority == priority }
        }
        
        // Sort by completion date (most recent first)
        return tasks.sorted { ($0.completedAt ?? $0.createdAt) > ($1.completedAt ?? $1.createdAt) }
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("History")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        Text("\(completedTasks.count) completed tasks")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 20)
                
                // Search and Filter Bar
                HStack(spacing: 12) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        
                        TextField("Search completed tasks...", text: $searchText)
                            .foregroundColor(.white)
                    }
                    .padding(12)
                    .background(Color(white: 0.15))
                    .cornerRadius(12)
                    
                    Button(action: { showFilterMenu.toggle() }) {
                        Image(systemName: selectedPriority == nil ? "line.3.horizontal.decrease" : "line.3.horizontal.decrease.circle.fill")
                            .foregroundColor(selectedPriority == nil ? .white : Color(red: 0.8, green: 0.9, blue: 0.4))
                            .font(.title3)
                    }
                    .confirmationDialog("Filter by Priority", isPresented: $showFilterMenu) {
                        Button("All Priorities") { selectedPriority = nil }
                        Button("Low Priority") { selectedPriority = .low }
                        Button("Medium Priority") { selectedPriority = .medium }
                        Button("High Priority") { selectedPriority = .high }
                        Button("Cancel", role: .cancel) {}
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                
                // Active Filter Indicator
                if selectedPriority != nil {
                    HStack {
                        Text("Filtered by: \(selectedPriority!.rawValue)")
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color(red: 0.8, green: 0.9, blue: 0.4).opacity(0.3))
                            .cornerRadius(12)
                        
                        Button(action: { selectedPriority = nil }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                }
                
                // Task List
                if filteredTasks.isEmpty {
                    EmptyHistoryView(hasSearch: !searchText.isEmpty || selectedPriority != nil)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(filteredTasks) { task in
                                HistoryTaskCard(task: task)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - History Task Card

struct HistoryTaskCard: View {
    let task: TaskModel
    
    private var priorityColor: Color {
        switch task.priority {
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
                        .strikethrough()
                    
                    if let completedAt = task.completedAt {
                        Text("Completed on \(completedAt, style: .date) at \(completedAt, style: .time)")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            }
            
            if !task.detail.isEmpty {
                Text(task.detail)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
            
            HStack(spacing: 8) {
                // Priority Badge
                HStack(spacing: 4) {
                    Image(systemName: "flag.fill")
                        .font(.caption2)
                    Text(task.priority.rawValue)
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
                
                // Due Date (if had one)
                if let dueDate = task.dueDate {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.caption2)
                        Text("Due: \(dueDate, style: .date)")
                            .font(.caption)
                    }
                    .foregroundColor(.gray)
                }
            }
        }
        .padding(16)
        .background(Color(white: 0.12))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.green.opacity(0.3), lineWidth: 2)
        )
    }
}

// MARK: - Empty State

struct EmptyHistoryView: View {
    let hasSearch: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: hasSearch ? "magnifyingglass" : "checkmark.circle")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text(hasSearch ? "No matching tasks" : "No completed tasks yet")
                .font(.title3)
                .foregroundColor(.white)
            
            Text(hasSearch ? "Try adjusting your search or filters" : "Complete some tasks to see them here")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

#Preview {
    HistoryScreen()
        .modelContainer(for: TaskModel.self)
}
