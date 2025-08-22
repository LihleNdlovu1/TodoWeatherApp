//
//  TaskListView.swift
//  TodoWeatherApp
//
//  Created by Lubelihle Ndlovu on 2025/06/20.
//
import SwiftUI
import SwiftData

struct TaskListView: View {
    @Environment(\.modelContext) private var context
    @Query private var tasks: [TaskModel]
    @State private var showingAddTask = false
    @State private var rotationAngle: Double = 0
    
    private var incompleteTasks: [TaskModel] {
        tasks.filter { !$0.isCompleted }
    }
    
    private var completedTasks: [TaskModel] {
        tasks.filter { $0.isCompleted }
    }

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottomTrailing) {
                // Background with subtle 3D perspective
                LinearGradient(
                    colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                List {
                    if !incompleteTasks.isEmpty {
                        Section(header:
                            Text("TO DO")
                                .font(.headline)
                                .foregroundColor(.primary)
                                .padding(.vertical, 4)
                                .scaleEffect(1.05)
                                .rotation3DEffect(
                                    .degrees(2),
                                    axis: (x: 1, y: 0, z: 0)
                                )
                        ) {
                            ForEach(Array(incompleteTasks.enumerated()), id: \.element.id) { index, task in
                                TaskRow(task: task) {
                                    toggleTask(task)
                                }
                                .listRowBackground(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemBackground))
                                        .shadow(
                                            color: .black.opacity(0.1),
                                            radius: 8,
                                            x: 4,
                                            y: 4
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.white.opacity(0.5), lineWidth: 1)
                                        )
                                        .rotation3DEffect(
                                            .degrees(Double(index) * 0.5),
                                            axis: (x: 0, y: 1, z: 0)
                                        )
                                        .scaleEffect(1.02)
                                )
                                .padding(.vertical, 2)
                            }
                            .onDelete { indexSet in
                                deleteIncompleteTasks(at: indexSet)
                            }
                        }
                    }
                    
                    if !completedTasks.isEmpty {
                        Section(header:
                            Text("COMPLETED")
                                .font(.headline)
                                .foregroundColor(.secondary)
                                .padding(.vertical, 4)
                                .scaleEffect(0.95)
                                .rotation3DEffect(
                                    .degrees(-1),
                                    axis: (x: 1, y: 0, z: 0)
                                )
                        ) {
                            ForEach(Array(completedTasks.enumerated()), id: \.element.id) { index, task in
                                TaskRow(task: task) {
                                    toggleTask(task)
                                }
                                .listRowBackground(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemGray6))
                                        .shadow(
                                            color: .black.opacity(0.05),
                                            radius: 4,
                                            x: 2,
                                            y: 2
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.green.opacity(0.3), lineWidth: 1)
                                        )
                                        .rotation3DEffect(
                                            .degrees(Double(index) * -0.3),
                                            axis: (x: 0, y: 1, z: 0)
                                        )
                                        .scaleEffect(0.98)
                                )
                                .padding(.vertical, 2)
                            }
                            .onDelete { indexSet in
                                deleteCompletedTasks(at: indexSet)
                            }
                        }
                    }
                    
                    if tasks.isEmpty {
                        Section {
                            VStack(spacing: 16) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.blue.opacity(0.6))
                                    .rotation3DEffect(
                                        .degrees(15),
                                        axis: (x: 1, y: 1, z: 0)
                                    )
                                    .scaleEffect(1.1)
                                
                                Text("No tasks yet")
                                    .font(.title2)
                                    .foregroundColor(.secondary)
                                    .italic()
                                    .rotation3DEffect(
                                        .degrees(5),
                                        axis: (x: 0, y: 1, z: 0)
                                    )
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(InsetGroupedListStyle())
                .navigationTitle("My Tasks")
                .rotation3DEffect(
                    .degrees(1),
                    axis: (x: 0, y: 1, z: 0)
                )
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                showingAddTask = true
                            }
                        }) {
                            Image(systemName: "plus")
                                .font(.headline)
                                .foregroundColor(.blue)
                                .rotation3DEffect(
                                    .degrees(rotationAngle),
                                    axis: (x: 0, y: 0, z: 1)
                                )
                        }
                    }
                }
                
                // Enhanced 3D floating action button
                Button(action: {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        showingAddTask = true
                        rotationAngle += 180
                    }
                }) {
                    ZStack {
                        // Shadow layer
                        Circle()
                            .fill(Color.black.opacity(0.2))
                            .frame(width: 70, height: 70)
                            .offset(x: 4, y: 4)
                            .blur(radius: 8)
                        
                        // Main button with isometric effect
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 66, height: 66)
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
                            )
                            .rotation3DEffect(
                                .degrees(15),
                                axis: (x: 1, y: -1, z: 0)
                            )
                            .scaleEffect(1.0)
                        
                        // Icon with 3D effect
                        Image(systemName: "pencil.tip")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .rotation3DEffect(
                                .degrees(rotationAngle),
                                axis: (x: 0, y: 0, z: 1)
                            )
                            .shadow(color: .black.opacity(0.3), radius: 2, x: 1, y: 1)
                    }
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
                .scaleEffect(showingAddTask ? 0.9 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: showingAddTask)
            }
        }
        .sheet(isPresented: $showingAddTask) {
            NavigationView {
                AddTaskView()
                    .rotation3DEffect(
                        .degrees(2),
                        axis: (x: 1, y: 0, z: 0)
                    )
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                rotationAngle = 5
            }
        }
    }
    
    private func toggleTask(_ task: TaskModel) {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            task.isCompleted.toggle()
            try? context.save()
        }
    }
    
    private func deleteIncompleteTasks(at offsets: IndexSet) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            for index in offsets {
                context.delete(incompleteTasks[index])
            }
            try? context.save()
        }
    }
    
    private func deleteCompletedTasks(at offsets: IndexSet) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            for index in offsets {
                context.delete(completedTasks[index])
            }
            try? context.save()
        }
    }
}
