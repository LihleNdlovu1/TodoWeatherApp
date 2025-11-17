//
//  EnhancedAddTaskView.swift
//  TodoWeatherApp
//
//  Enhanced task creation with priority, category, due date, recurrence, and reminders
//

import SwiftUI
import SwiftData

struct EnhancedAddTaskView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var title = ""
    @State private var detail = ""
    @State private var selectedPriority: TaskPriority = .medium
    @State private var selectedCategory: TaskCategory = .personal
    @State private var selectedRecurrence: TaskRecurrence = .none
    @State private var hasDueDate = false
    @State private var dueDate = Date()
    @State private var hasReminder = false
    @State private var reminderTime = Date()
    @State private var showingSuccess = false
    
    private let notificationService = NotificationService()
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Title Section
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Task Title")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            
                            TextField("Enter task title", text: $title)
                                .font(.system(size: 18))
                                .foregroundColor(.white)
                                .padding()
                                .background(Color(white: 0.15))
                                .cornerRadius(12)
                        }
                        
                        // Description Section
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description (Optional)")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            
                            TextEditor(text: $detail)
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                                .frame(height: 100)
                                .padding(8)
                                .background(Color(white: 0.15))
                                .cornerRadius(12)
                                .scrollContentBackground(.hidden)
                        }
                        
                        // Priority Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Priority")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            
                            HStack(spacing: 12) {
                                ForEach([TaskPriority.low, .medium, .high], id: \.self) { priority in
                                    PriorityButton(
                                        priority: priority,
                                        isSelected: selectedPriority == priority,
                                        action: { selectedPriority = priority }
                                    )
                                }
                            }
                        }
                        
                        // Category Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Category")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(TaskCategory.allCases, id: \.self) { category in
                                        CategoryButton(
                                            category: category,
                                            isSelected: selectedCategory == category,
                                            action: { selectedCategory = category }
                                        )
                                    }
                                }
                            }
                        }
                        
                        // Due Date Section
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle(isOn: $hasDueDate) {
                                HStack {
                                    Image(systemName: "calendar")
                                        .foregroundColor(Color(red: 0.8, green: 0.9, blue: 0.4))
                                    Text("Set Due Date")
                                        .foregroundColor(.white)
                                }
                            }
                            .tint(Color(red: 0.8, green: 0.9, blue: 0.4))
                            
                            if hasDueDate {
                                DatePicker("Due Date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                    .datePickerStyle(.compact)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color(white: 0.15))
                                    .cornerRadius(12)
                            }
                        }
                        
                        // Reminder Section
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle(isOn: $hasReminder) {
                                HStack {
                                    Image(systemName: "bell.fill")
                                        .foregroundColor(.orange)
                                    Text("Set Reminder")
                                        .foregroundColor(.white)
                                }
                            }
                            .tint(.orange)
                            
                            if hasReminder {
                                DatePicker("Reminder Time", selection: $reminderTime, displayedComponents: [.date, .hourAndMinute])
                                    .datePickerStyle(.compact)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color(white: 0.15))
                                    .cornerRadius(12)
                            }
                        }
                        
                        // Recurrence Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recurrence")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            
                            Picker("Recurrence", selection: $selectedRecurrence) {
                                ForEach(TaskRecurrence.allCases, id: \.self) { recurrence in
                                    Text(recurrence.rawValue).tag(recurrence)
                                }
                            }
                            .pickerStyle(.segmented)
                            .background(Color(white: 0.15))
                            .cornerRadius(8)
                        }
                        
                        // Save Button
                        Button(action: saveTask) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Create Task")
                                    .fontWeight(.semibold)
                            }
                            .font(.system(size: 18))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(red: 0.8, green: 0.9, blue: 0.4))
                            .cornerRadius(16)
                        }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .opacity(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1.0)
                        .padding(.top, 8)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .preferredColorScheme(.dark)
            .alert("Task Created!", isPresented: $showingSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your task has been created successfully!")
            }
        }
    }
    
    private func saveTask() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        
        let task = TaskModel(
            title: trimmedTitle,
            detail: detail,
            isCompleted: false,
            dueDate: hasDueDate ? dueDate : nil,
            reminderTime: hasReminder ? reminderTime : nil,
            priority: selectedPriority,
            recurrence: selectedRecurrence,
            category: selectedCategory
        )
        
        context.insert(task)
        
        // Schedule notification if reminder is set
        if hasReminder {
            Task {
                let authorized = await notificationService.requestAuthorization()
                if authorized {
                    if let notificationId = await notificationService.scheduleNotification(for: task) {
                        task.notificationId = notificationId
                    }
                }
            }
        }
        
        do {
            try context.save()
            showingSuccess = true
        } catch {
            print("❌ Failed to save task: \(error)")
        }
    }
}

// MARK: - Priority Button

struct PriorityButton: View {
    let priority: TaskPriority
    let isSelected: Bool
    let action: () -> Void
    
    private var color: Color {
        switch priority {
        case .low: return .blue
        case .medium: return .orange
        case .high: return .red
        case .overdue: return .purple
        }
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: "flag.fill")
                    .font(.title3)
                Text(priority.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .black : color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? color : Color(white: 0.15))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(color, lineWidth: isSelected ? 0 : 1)
            )
        }
    }
}

// MARK: - Category Button

struct CategoryButton: View {
    let category: TaskCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.caption)
                Text(category.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .black : .white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? Color(red: 0.8, green: 0.9, blue: 0.4) : Color(white: 0.15))
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color(red: 0.8, green: 0.9, blue: 0.4), lineWidth: isSelected ? 0 : 1)
            )
        }
    }
}

#Preview {
    EnhancedAddTaskView()
        .modelContainer(for: TaskModel.self)
}
