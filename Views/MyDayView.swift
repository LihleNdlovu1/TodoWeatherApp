//
//  MyDay.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/08/15.

import SwiftUI
import SwiftData
//
struct MyDayView: View {
    @Environment(\.modelContext) private var context
    @Query private var allTasks: [TaskModel]
    @State private var selectedDate = Date()
    @State private var showingAddTask = false
    @State private var calendarRotation: Double = 0
    
    // Filter tasks for selected date (using createdAt for now)
    private var tasksForSelectedDate: [TaskModel] {
        allTasks.filter { task in
            Calendar.current.isDate(task.createdAt, inSameDayAs: selectedDate)
        }
    }
    
    private var completedTasksForDate: [TaskModel] {
        tasksForSelectedDate.filter { $0.isCompleted }
    }
    
    private var incompleteTasksForDate: [TaskModel] {
        tasksForSelectedDate.filter { !$0.isCompleted }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // 3D Background
                LinearGradient(
                    colors: [
                        Color.blue.opacity(0.1),
                        Color.purple.opacity(0.05),
                        Color.orange.opacity(0.1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // 3D Date Picker Card
                        VStack(spacing: 16) {
                            // Date Header with 3D effect
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(selectedDate.formatted(date: .abbreviated, time: .omitted))
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.primary, .blue],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                    
                                    Text(selectedDate.formatted(date: .complete, time: .omitted))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                .rotation3DEffect(
                                    .degrees(2),
                                    axis: (x: 0, y: 1, z: 0)
                                )
                                
                                Spacer()
                                
                                // Task summary badge with 3D effect
                                VStack(spacing: 4) {
                                    Text("\(tasksForSelectedDate.count)")
                                        .font(.title)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.blue)
                                    
                                    Text("Tasks")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(12)
                                .background(
                                    Circle()
                                        .fill(.ultraThinMaterial)
                                        .overlay(
                                            Circle()
                                                .stroke(.blue.opacity(0.3), lineWidth: 1)
                                        )
                                        .rotation3DEffect(
                                            .degrees(15),
                                            axis: (x: 1, y: -1, z: 0)
                                        )
                                        .shadow(color: .blue.opacity(0.2), radius: 8, x: 4, y: 4)
                                )
                            }
                            
                            // Compact Calendar with 3D transforms
                            DatePicker(
                                "Select Date",
                                selection: $selectedDate,
                                displayedComponents: .date
                            )
                            .datePickerStyle(.compact)
                            .rotation3DEffect(
                                .degrees(calendarRotation),
                                axis: (x: 0, y: 1, z: 0)
                            )
                            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: calendarRotation)
                            .onChange(of: selectedDate) { _, _ in
                                withAnimation {
                                    calendarRotation += 5
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    withAnimation {
                                        calendarRotation = 0
                                    }
                                }
                            }
                        }
                        .padding(20)
                        .background(
                            ZStack {
                                // 3D shadow layer
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.black.opacity(0.1))
                                    .offset(x: 6, y: 6)
                                    .blur(radius: 8)
                                
                                // Main card with isometric effect
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.ultraThinMaterial)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(
                                                LinearGradient(
                                                    colors: [.blue.opacity(0.3), .purple.opacity(0.2)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 1
                                            )
                                    )
                                    .rotation3DEffect(
                                        .degrees(2),
                                        axis: (x: 1, y: -1, z: 0)
                                    )
                            }
                        )
                        
                        // Task Progress Card with 3D visualization
                        if !tasksForSelectedDate.isEmpty {
                            TaskProgressCard(
                                totalTasks: tasksForSelectedDate.count,
                                completedTasks: completedTasksForDate.count
                            )
                        }
                        
                        // Incomplete Tasks Section
                        if !incompleteTasksForDate.isEmpty {
                            TaskSection(
                                title: "Today's Tasks",
                                tasks: incompleteTasksForDate,
                                accentColor: .blue,
                                onToggleTask: { task in
                                    toggleTask(task)
                                }
                            )
                        }
                        
                        // Completed Tasks Section
                        if !completedTasksForDate.isEmpty {
                            TaskSection(
                                title: "Completed",
                                tasks: completedTasksForDate,
                                accentColor: .green,
                                onToggleTask: { task in
                                    toggleTask(task)
                                }
                            )
                        }
                        
                        // Empty state with 3D illustration
                        if tasksForSelectedDate.isEmpty {
                            EmptyDayView(selectedDate: selectedDate)
                        }
                        
                        // Spacer for floating button
                        Spacer(minLength: 80)
                    }
                    .padding(.horizontal, 20)
                }
                
                // 3D Floating Add Task Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        
                        Button(action: {
                            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                showingAddTask = true
                            }
                        }) {
                            ZStack {
                                // 3D shadow
                                Circle()
                                    .fill(Color.black.opacity(0.2))
                                    .frame(width: 70, height: 70)
                                    .offset(x: 4, y: 6)
                                    .blur(radius: 10)
                                
                                // Main button with isometric effect
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [.blue, .blue.opacity(0.8)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 66, height: 66)
                                    .overlay(
                                        Circle()
                                            .stroke(.white.opacity(0.3), lineWidth: 2)
                                    )
                                    .rotation3DEffect(
                                        .degrees(15),
                                        axis: (x: 1, y: -1, z: 0)
                                    )
                                
                                // Plus icon with depth
                                Image(systemName: "plus")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white)
                                    .shadow(color: .black.opacity(0.3), radius: 2, x: 1, y: 1)
                            }
                        }
                        .scaleEffect(showingAddTask ? 0.95 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showingAddTask)
                        
                        Spacer().frame(width: 20)
                    }
                    
                    Spacer().frame(height: 34)
                }
            }
        }
        .navigationTitle("Day View")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showingAddTask) {
     //       AddTaskView(presetDate: selectedDate)
        }
    }
    
    private func toggleTask(_ task: TaskModel) {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            task.isCompleted.toggle()
            try? context.save()
        }
    }
}

// MARK: - Task Progress Card
struct TaskProgressCard: View {
    let totalTasks: Int
    let completedTasks: Int
    @State private var animateProgress = false
    
    private var progressPercentage: Double {
        guard totalTasks > 0 else { return 0 }
        return Double(completedTasks) / Double(totalTasks)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Progress")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("\(completedTasks) of \(totalTasks) completed")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .rotation3DEffect(
                    .degrees(1),
                    axis: (x: 0, y: 1, z: 0)
                )
                
                Spacer()
                
                // 3D Progress Circle
                ZStack {
                    // Background circle with 3D shadow
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                        .frame(width: 80, height: 80)
                        .shadow(color: .black.opacity(0.1), radius: 4, x: 2, y: 2)
                    
                    // Progress circle with isometric effect
                    Circle()
                        .trim(from: 0, to: animateProgress ? progressPercentage : 0)
                        .stroke(
                            AngularGradient(
                                colors: [.green, .blue, .green],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                        .rotation3DEffect(
                            .degrees(10),
                            axis: (x: 1, y: -1, z: 0)
                        )
                    
                    // Percentage text with 3D effect
                    Text("\(Int(progressPercentage * 100))%")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                        .rotation3DEffect(
                            .degrees(5),
                            axis: (x: 1, y: 0, z: 0)
                        )
                }
            }
        }
        .padding(20)
        .background(
            ZStack {
                // 3D shadow
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black.opacity(0.08))
                    .offset(x: 4, y: 4)
                
                // Main background
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [.green.opacity(0.3), .blue.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .rotation3DEffect(
                        .degrees(1),
                        axis: (x: 1, y: -1, z: 0)
                    )
            }
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2)) {
                animateProgress = true
            }
        }
    }
}

// MARK: - Task Section
struct TaskSection: View {
    let title: String
    let tasks: [TaskModel]
    let accentColor: Color
    let onToggleTask: (TaskModel) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section header with 3D effect
            HStack {
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [accentColor, accentColor.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .rotation3DEffect(
                        .degrees(2),
                        axis: (x: 0, y: 1, z: 0)
                    )
                
                Spacer()
                
                // Task count badge
                Text("\(tasks.count)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(accentColor.opacity(0.2))
                            .rotation3DEffect(
                                .degrees(10),
                                axis: (x: 1, y: -1, z: 0)
                            )
                    )
                    .foregroundStyle(accentColor)
            }
            
            // Task list with 3D staggered effect
            LazyVStack(spacing: 12) {
                ForEach(Array(tasks.enumerated()), id: \.element.id) { index, task in
                    TaskRow(task: task) {
                        onToggleTask(task)
                    }
                    .rotation3DEffect(
                        .degrees(Double(index) * 0.5),
                        axis: (x: 0, y: 1, z: 0)
                    )
                    .offset(x: CGFloat(index % 2) * 2) // Subtle offset for isometric feel
                }
            }
        }
    }
}

// MARK: - Empty Day View
struct EmptyDayView: View {
    let selectedDate: Date
    @State private var floatAnimation = false
    @State private var rotationAnimation = false
    
    var body: some View {
        VStack(spacing: 24) {
            // 3D Calendar icon with floating animation
            ZStack {
                // Shadow layer
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.black.opacity(0.1))
                    .frame(width: 80, height: 80)
                    .offset(x: 4, y: 4)
                    .blur(radius: 6)
                
                // Main icon with isometric effect
                Image(systemName: "calendar.badge.plus")
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .rotation3DEffect(
                        .degrees(15),
                        axis: (x: 1, y: -1, z: 0)
                    )
                    .rotation3DEffect(
                        .degrees(rotationAnimation ? 5 : -5),
                        axis: (x: 0, y: 1, z: 0)
                    )
                    .offset(y: floatAnimation ? -8 : 0)
            }
            
            VStack(spacing: 12) {
                Text("No tasks for")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .rotation3DEffect(
                        .degrees(2),
                        axis: (x: 0, y: 1, z: 0)
                    )
                
                Text(selectedDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.primary, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .rotation3DEffect(
                        .degrees(-1),
                        axis: (x: 1, y: 0, z: 0)
                    )
                
                Text("Tap + to add your first task")
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
                    .rotation3DEffect(
                        .degrees(1),
                        axis: (x: 0, y: -1, z: 0)
                    )
            }
        }
        .padding(40)
        .onAppear {
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                floatAnimation = true
                rotationAnimation = true
            }
        }
    }
}

// MARK: - Enhanced Add Task View (with preset date)
    

#Preview {
    MyDayView()
        .modelContainer(for: TaskModel.self, inMemory: true)
}
